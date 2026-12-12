// обработка выбора связанных записей и подтверждение удаления
(() => {
    document.querySelectorAll('[data-confirm-delete]').forEach((form) => {
        form.addEventListener('submit', (event) => {
            if (!window.confirm('Удалить эту запись?')) event.preventDefault();
        });
    });

    const personalNames = new Set(['surname', 'first_name', 'patronymic']);
    const nameMessage = 'Используйте буквы. Между частями допустимы пробел, дефис или апостроф.';
    const form = document.querySelector('.edit-form');
    form?.querySelectorAll('.edit-field').forEach(group => {
        const field = group.querySelector('input, select');
        const error = group.querySelector('.field-error');
        if (!field || !error) return;
        const control = group.querySelector('[data-open-lookup]') || field;
        control.setAttribute('aria-describedby', error.id);
        function showError(message) {
            group.classList.toggle('has-errors', Boolean(message));
            control.setAttribute('aria-invalid', String(Boolean(message)));
            error.textContent = message;
            error.hidden = !message;
        }

        function invalidCharacters(text) {
            if (field.inputMode === 'decimal' && !/^[0-9]*(?:[,.][0-9]{0,2})?$/.test(text)) {
                return 'Только цифры и один разделитель (запятая или точка). После него допускается до двух цифр.';
            }
            if (personalNames.has(field.name) && /[^\p{L}\p{M} '’ʼ‐‑-]/u.test(text)) return nameMessage;
            if (field.name === 'inn' && /[^0-9]/.test(text)) return 'В ИНН допустимы только цифры.';
            if (field.name === 'phone' && /[^0-9+() -]/.test(text)) return 'Введите телефон, например +7 (900) 123-45-67.';
            return '';
        }
        let previousValue = field.value;
        let cursor = field.value.length;
        field.addEventListener('beforeinput', event => {
            if (event.isComposing) return;
            previousValue = field.value;
            cursor = field.selectionStart;
            if (!event.data || !event.cancelable || cursor == null) return;
            const candidate = field.value.slice(0, cursor) + event.data + field.value.slice(field.selectionEnd);
            const message = invalidCharacters(candidate);
            if (message) {
                event.preventDefault();
                showError(message);
            }
        });
        function check(complete) {
            const value = field.value.trim();
            let message = invalidCharacters(value);
            if (!message && complete && value) {
                if (personalNames.has(field.name) && !/^\p{L}[\p{L}\p{M}]*(?:[ '’ʼ‐‑-]\p{L}[\p{L}\p{M}]*)*$/u.test(value)) {
                    message = nameMessage;
                } else if (field.name === 'inn' && value.length !== 12) {
                    message = 'ИНН сотрудника должен содержать 12 цифр.';
                } else if (['name', 'reason'].includes(field.name) && !/\p{L}/u.test(value)) {
                    message = 'Добавьте текст. Одних цифр или знаков недостаточно.';
                } else if (field.inputMode === 'decimal' && !/^[0-9]+(?:[,.][0-9]{1,2})?$/.test(value)) {
                    message = 'Введите неотрицательное число, например 12 или 12,50.';
                }
            }
            showError(message);
        }
        // Вставка и автозаполнение могут обходить отменяемое событие beforeinput.
        function validateInput(event) {
            if (event.isComposing) return;
            const message = invalidCharacters(field.value);
            if (message) {
                field.value = previousValue;
                if (cursor != null && field.selectionStart != null) field.setSelectionRange(cursor, cursor);
                showError(message);
                return;
            }
            previousValue = field.value;
            cursor = field.selectionStart;
            check(false);
        }
        field.addEventListener('input', validateInput);
        field.addEventListener('compositionend', validateInput);
        field.addEventListener('change', () => check(true));
    });

    const dialog = document.querySelector('#lookup-dialog');
    if (!dialog) return;

    const searchForm = dialog.querySelector('[data-lookup-form]');
    const head = dialog.querySelector('[data-lookup-head]');
    const body = dialog.querySelector('[data-lookup-body]');
    const count = dialog.querySelector('[data-lookup-count]');
    const pageLabel = dialog.querySelector('[data-lookup-page]');
    const extra = dialog.querySelector('[data-extra-filters]');
    const previous = dialog.querySelector('[data-lookup-prev]');
    const next = dialog.querySelector('[data-lookup-next]');
    window.addEventListener('pageshow', () => {
        if (dialog.open) dialog.close();
    });
    let endpoint = '';
    let activeField = '';
    let currentPage = 1;
    let pageCount = 1;
    let sort = 'pk';
    let pending;
    dialog.addEventListener('close', () => {
        if (dialog.open) return;
        pending?.abort();
        endpoint = '';
        activeField = '';
    });

    function addFilter(labelText, name, options, type = 'select') {
        const label = document.createElement('label');
        label.append(document.createTextNode(labelText));
        let control;
        if (type === 'date') {
            control = document.createElement('input');
            control.type = 'date';
        } else {
            control = document.createElement('select');
            const all = document.createElement('option');
            all.value = '';
            all.textContent = 'Все';
            control.append(all);
            options.forEach(([value, text]) => {
                const option = document.createElement('option');
                option.value = value;
                option.textContent = text;
                control.append(option);
            });
        }
        control.name = name;
        label.append(control);
        extra.append(label);
    }

    function showMessage(message) {
        body.replaceChildren();
        const row = document.createElement('tr');
        const cell = document.createElement('td');
        cell.colSpan = 10;
        cell.textContent = message;
        row.append(cell);
        body.append(row);
        dialog.querySelector('.lookup-table-scroll').scrollTop = 0;
    }

    async function loadRecords(page = 1) {
        if (!dialog.open || !endpoint || !activeField) return;
        pending?.abort();
        const request = new AbortController();
        pending = request;
        const params = new URLSearchParams(new FormData(searchForm));
        params.set('page', String(page));
        params.set('sort', sort);
        const refund = document.querySelector('[data-related-id="return_field"]');
        if (activeField === 'product' && refund?.value) params.set('return_id', refund.value);
        previous.disabled = next.disabled = true;
        body.setAttribute('aria-busy', 'true');
        showMessage('Загрузка...');
        try {
            const response = await fetch(`${endpoint}?${params}`, {
                headers: {'X-Requested-With': 'XMLHttpRequest', Accept: 'application/json'},
                signal: request.signal,
            });
            if (response.redirected || response.status === 403) {
                showMessage('Проверьте, что вы вошли в систему и у вас есть доступ к списку.');
                count.textContent = 'Список недоступен.';
                return;
            }
            if (response.status === 400 && response.headers.get('Content-Type')?.includes('application/json')) {
                const result = await response.json();
                if (request.signal.aborted || !dialog.open) return;
                showMessage(result.error);
                count.textContent = 'Проверьте фильтры.';
                pageLabel.textContent = '';
                currentPage = pageCount = 1;
                return;
            }
            if (!response.ok || !response.headers.get('Content-Type')?.includes('application/json')) {
                throw new Error('Invalid lookup response');
            }
            const result = await response.json();
            if (request.signal.aborted || !dialog.open) return;
            currentPage = result.page;
            pageCount = Math.max(1, result.pages);
            sort = result.sort;
            const focusedSort = head.contains(document.activeElement) ? document.activeElement.dataset.field : null;
            head.replaceChildren();
            const headRow = document.createElement('tr');
            let nextFocus;
            result.columns.forEach((title, index) => {
                const cell = document.createElement('th');
                cell.scope = 'col';
                const field = result.sort_fields[index];
                const direction = sort === field ? 'ascending' : sort === '-' + field ? 'descending' : 'none';
                cell.setAttribute('aria-sort', direction);
                const button = document.createElement('button');
                button.type = 'button';
                button.className = 'lookup-sort';
                button.dataset.field = field;
                button.setAttribute('aria-label', title + ': сортировать по ' + (direction === 'ascending' ? 'убыванию' : 'возрастанию'));
                button.title = button.getAttribute('aria-label');
                button.append(document.createTextNode(title));
                const arrow = document.createElement('span');
                arrow.className = 'lookup-sort-arrow';
                arrow.setAttribute('aria-hidden', 'true');
                arrow.textContent = direction === 'ascending' ? '↑' : direction === 'descending' ? '↓' : '↕';
                button.append(arrow);
                button.addEventListener('click', () => {
                    sort = sort === field ? '-' + field : field;
                    loadRecords(1);
                });
                cell.append(button);
                headRow.append(cell);
                if (focusedSort === field) nextFocus = button;
            });
            const actions = document.createElement('th');
            actions.scope = 'col';
            actions.setAttribute('aria-label', 'Действия');
            headRow.append(actions);
            head.append(headRow);
            nextFocus?.focus({preventScroll: true});
            body.replaceChildren();
            if (!result.rows.length) showMessage('По этим условиям записей нет.');
            result.rows.forEach((record) => {
                const row = document.createElement('tr');
                record.cells.forEach((value) => {
                    const cell = document.createElement('td');
                    cell.textContent = value;
                    row.append(cell);
                });
                const action = document.createElement('td');
                const choose = document.createElement('button');
                choose.type = 'button';
                choose.className = 'lookup-choice';
                choose.textContent = 'Выбрать';
                choose.dataset.id = record.id;
                choose.dataset.label = record.label;
                action.append(choose);
                row.append(action);
                body.append(row);
            });
            count.textContent = `Найдено: ${result.count}`;
            pageLabel.textContent = `Страница ${currentPage} из ${pageCount}`;
            if (!extra.childElementCount) {
                const labels = {position: 'Должность', category: 'Категория', payment_method: 'Способ оплаты'};
                Object.entries(result.filters).forEach(([name, options]) => addFilter(labels[name] || name, name, options));
                if (result.date_filters) {
                    addFilter('Дата с', 'date_from', [], 'date');
                    addFilter('Дата по', 'date_to', [], 'date');
                }
            }
        } catch (error) {
            if (request.signal.aborted) return;
            showMessage('Не удалось загрузить записи. Нажмите «Найти», чтобы повторить запрос.');
            count.textContent = 'Ошибка загрузки.';
        } finally {
            if (pending === request) {
                pending = null;
                body.removeAttribute('aria-busy');
                previous.disabled = currentPage <= 1;
                next.disabled = currentPage >= pageCount;
            }
        }
    }

    document.querySelectorAll('[data-open-lookup]').forEach((button) => {
        button.addEventListener('click', () => {
            endpoint = button.dataset.url;
            activeField = button.dataset.field;
            sort = 'pk';
            currentPage = pageCount = 1;
            head.replaceChildren();
            count.textContent = pageLabel.textContent = '';
            searchForm.reset();
            extra.replaceChildren();
            dialog.showModal();
            loadRecords(1);
            searchForm.querySelector('[name="q"]').focus();
        });
    });
    dialog.querySelector('[data-close-lookup]').addEventListener('click', () => dialog.close());
    dialog.addEventListener('click', (event) => {
        if (event.target === dialog) dialog.close();
        const choice = event.target.closest('.lookup-choice');
        if (!choice) return;
        const hidden = document.querySelector(`[data-related-id="${CSS.escape(activeField)}"]`);
        const picker = hidden?.closest('.edit-field, .filter-picker')?.querySelector('[data-selection-label]');
        if (hidden && picker) {
            if (activeField === 'return_field' && hidden.value !== choice.dataset.id) {
                const product = document.querySelector('[data-related-id="product"]');
                if (product) {
                    product.value = '';
                    product.closest('.edit-field').querySelector('[data-selection-label]').textContent = 'Выберите запись';
                }
            }
            hidden.value = choice.dataset.id;
            hidden.dispatchEvent(new Event('change', {bubbles: true}));
            picker.textContent = choice.dataset.label;
        }
        dialog.close();
    });
    searchForm.addEventListener('submit', (event) => { event.preventDefault(); loadRecords(1); });
    previous.addEventListener('click', () => loadRecords(currentPage - 1));
    next.addEventListener('click', () => loadRecords(currentPage + 1));
})();
