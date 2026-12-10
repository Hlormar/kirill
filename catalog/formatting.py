# форматирование значений
def duration(seconds):
    minutes, remainder = divmod(int(seconds), 60)
    return f'{minutes}:{remainder:02d}'
