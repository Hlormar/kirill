# управление локальной базой
"""Local PostgreSQL instance owned by this copy of the teaching project."""
import json
import os
import re
import secrets
import shutil
import socket
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent
RUNTIME = ROOT / '.runtime'
CONFIG_FILE = RUNTIME / 'local-database.json'
PASSWORD_FILE = RUNTIME / 'database-password'
DATA_DIR = RUNTIME / 'postgresql'


def read_config():
    if not CONFIG_FILE.is_file():
        return None
    return json.loads(CONFIG_FILE.read_text(encoding='utf-8'))


def write_config(config):
    RUNTIME.mkdir(exist_ok=True)
    temporary = CONFIG_FILE.with_suffix('.tmp')
    temporary.write_text(json.dumps(config, ensure_ascii=False, indent=2), encoding='utf-8')
    temporary.replace(CONFIG_FILE)


def run_process(arguments, *, env=None, log=None, check=True):
    options = {'cwd': ROOT, 'env': env, 'creationflags': subprocess.CREATE_NO_WINDOW if os.name == 'nt' else 0}
    if log is not None:
        with Path(log).open('a', encoding='utf-8') as output:
            result = subprocess.run([str(a) for a in arguments], stdout=output, stderr=subprocess.STDOUT, **options)
    else:
        result = subprocess.run([str(a) for a in arguments], stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
                                encoding='utf-8', errors='replace', **options)
    if check and result.returncode:
        details = f' Подробности: {log}' if log else '\n' + result.stdout[-2000:]
        raise RuntimeError(f'Не удалось выполнить {Path(arguments[0]).name}.{details}')
    return result


def postgres_major(directory):
    output = run_process([directory / 'pg_ctl.exe', '--version']).stdout
    match = re.search(r'PostgreSQL\)\s+(\d+)', output)
    return int(match[1]) if match else 0


def find_postgres_bin(preferred=None, required_major=None):
    candidates = []
    if preferred:
        candidates.append(Path(preferred))
    executable = shutil.which('pg_ctl')
    if executable:
        candidates.append(Path(executable).parent)
    installed = Path(os.environ.get('ProgramFiles', 'C:/Program Files')) / 'PostgreSQL'
    if installed.is_dir():
        candidates.extend(sorted(installed.glob('*/bin'), reverse=True))
    for directory in candidates:
        if all((directory / name).is_file() for name in ['pg_ctl.exe', 'initdb.exe', 'postgres.exe', 'psql.exe']):
            major = postgres_major(directory)
            if major >= 18 and (required_major is None or major == required_major):
                return directory.resolve()
    version = str(required_major) if required_major is not None else '18 или новее'
    raise RuntimeError(f'Не найдены программы PostgreSQL {version}. Установите PostgreSQL или укажите '
                       '-PostgresBin "C:\\Program Files\\PostgreSQL\\18\\bin" при запуске setup.ps1.')


def free_port(preferred=55433):
    for port in range(preferred, preferred + 100):
        with socket.socket() as probe:
            if os.name == 'nt':
                probe.setsockopt(socket.SOL_SOCKET, socket.SO_EXCLUSIVEADDRUSE, 1)
            try:
                probe.bind(('127.0.0.1', port))
                return port
            except OSError:
                pass
    raise RuntimeError('Не найден свободный локальный порт для PostgreSQL.')


def password():
    if not PASSWORD_FILE.is_file():
        raise RuntimeError('Не найден локальный пароль базы. Выполните setup.ps1.')
    return PASSWORD_FILE.read_text(encoding='utf-8').strip()


def database_options(config):
    return {'host': config['host'], 'port': config['port'], 'dbname': config['database'],
            'user': config['user'], 'password': password(), 'connect_timeout': 8}


def setup_instance(preferred_bin=None):
    RUNTIME.mkdir(exist_ok=True)
    config = read_config()
    version_file = DATA_DIR / 'PG_VERSION'
    required = int(version_file.read_text().strip()) if version_file.exists() else None
    binary_dir = find_postgres_bin(preferred_bin or (config or {}).get('bin'), required)
    if config is None:
        config = {'host': '127.0.0.1', 'port': free_port(), 'database': 'stroitelny_magazin_11_12',
                  'user': 'shop_lab', 'bin': str(binary_dir)}
        if DATA_DIR.exists() and any(DATA_DIR.iterdir()):
            raise RuntimeError('Найдены данные PostgreSQL без настроек проекта. Существующие файлы сохранены.')
    config['bin'] = str(binary_dir)
    if not PASSWORD_FILE.exists():
        if version_file.exists():
            raise RuntimeError('У существующей локальной базы отсутствует файл пароля. Данные сохранены.')
        PASSWORD_FILE.write_text(secrets.token_urlsafe(32) + '\n', encoding='utf-8')
    write_config(config)
    if not version_file.exists():
        print('Создание отдельного локального экземпляра PostgreSQL...', flush=True)
        run_process([binary_dir / 'initdb.exe', '-D', DATA_DIR, '-U', config['user'],
                     '--pwfile', PASSWORD_FILE, '--auth=scram-sha-256', '--encoding=UTF8',
                     '--locale-provider=builtin', '--locale=C', '--builtin-locale=C.UTF-8'], log=RUNTIME / 'initdb.log')
    return ensure_running()


def ensure_running():
    config = read_config()
    if config is None:
        return None
    if not (DATA_DIR / 'PG_VERSION').is_file():
        raise RuntimeError('Подготовка базы не завершена. Выполните setup.ps1.')
    major = int((DATA_DIR / 'PG_VERSION').read_text().strip())
    binary_dir = find_postgres_bin(config.get('bin'), major)
    config['bin'] = str(binary_dir)
    status = run_process([binary_dir / 'pg_ctl.exe', '-D', DATA_DIR, 'status'], check=False)
    if status.returncode:
        config['port'] = free_port(config['port'])
        write_config(config)
        print(f'Запуск локальной PostgreSQL на порту {config["port"]}...', flush=True)
        run_process([binary_dir / 'pg_ctl.exe', '-D', DATA_DIR, '-l', RUNTIME / 'postgresql.log',
                     '-o', f'-h 127.0.0.1 -p {config["port"]}', '-w', '-t', '30', 'start'],
                    log=RUNTIME / 'pg_ctl.log')
    return config


def stop_instance():
    config = read_config()
    if config is not None and (DATA_DIR / 'PG_VERSION').exists():
        binary_dir = find_postgres_bin(config.get('bin'), int((DATA_DIR / 'PG_VERSION').read_text().strip()))
        run_process([binary_dir / 'pg_ctl.exe', '-D', DATA_DIR, '-m', 'fast', '-w', '-t', '30', 'stop'],
                    log=RUNTIME / 'pg_ctl.log')
