// обработка выбора связанных записей и подтверждение удаления
(() => {
    document.querySelectorAll('[data-confirm-delete]').forEach((form) => {
        form.addEventListener('submit', (event) => {
            if (!window.confirm('Удалить эту запись?')) event.preventDefault();
        });
    });

    const dialog = document.querySelector('#lookup-dialog');
    if (!dialog) return;

    const searchForm = dialog.querySelector('[data-lookup-form]');
    const head = dialog.querySelector('[data-lookup-head]');
    const body = dialog.querySelector('[data-lookup-body]');
    const count = dialog.querySelector('[data-lookup-count]');
    const pageLabel = dialog.querySelector('[data-lookup-page]');
    const extra = dialog.querySelector('[data-extra-filters]');
    if (dialog.open) dialog.close();
    window.addEventListener('pageshow', () => {
        if (dialog.open) dialog.close();
    });
    let endpoint = '';
    let activeField = '';
    let currentPage = 1;
    let pageCount = 1;
    let loading = false;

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

    function showLoading() {
        body.replaceChildren();
        const row = document.createElement('tr');
        const cell = document.createElement('td');
        cell.colSpan = 10;
        cell.textContent = 'Загрузка...';
        row.append(cell);
        body.append(row);
        loading = true;
        body.setAttribute('aria-busy', 'true');
        dialog.querySelector('[data-lookup-prev]').disabled = true;
        dialog.querySelector('[data-lookup-next]').disabled = true;
    }

    async function loadRecords(page = 1) {
        if (loading) return;
        loading = true;
        const params = new URLSearchParams(new FormData(searchForm));
        params.set('page', String(page));
        showLoading();
        try {
            const response = await fetch(`${endpoint}?${params}`, {headers: {'X-Requested-With': 'XMLHttpRequest'}});
            if (!response.ok) throw new Error('Не удалось загрузить список. Проверьте доступ и повторите поиск.');
            const result = await response.json();
            currentPage = result.page;
            pageCount = Math.max(1, result.pages);
            head.replaceChildren();
            const headRow = document.createElement('tr');
            result.columns.concat(['']).forEach((title) => {
                const cell = document.createElement('th');
                cell.textContent = title;
                headRow.append(cell);
            });
            head.append(headRow);
            body.replaceChildren();
            if (!result.rows.length) {
                const row = document.createElement('tr');
                const cell = document.createElement('td');
                cell.colSpan = result.columns.length + 1;
                cell.textContent = 'По этим условиям записей нет.';
                row.append(cell);
                body.append(row);
            }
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
            dialog.querySelector('[data-lookup-prev]').disabled = currentPage <= 1;
            dialog.querySelector('[data-lookup-next]').disabled = currentPage >= pageCount;
            if (!extra.childElementCount) {
                const labels = {position: 'Должность', category: 'Категория', payment_method: 'Способ оплаты'};
                Object.entries(result.filters).forEach(([name, options]) => addFilter(labels[name] || name, name, options));
                if (result.date_filters) {
                    addFilter('Дата с', 'date_from', [], 'date');
                    addFilter('Дата по', 'date_to', [], 'date');
                }
            }
        } catch (error) {
            body.replaceChildren();
            const row = document.createElement('tr');
            const cell = document.createElement('td');
            cell.colSpan = 10;
            cell.textContent = error.message;
            row.append(cell);
            body.append(row);
            count.textContent = 'Не удалось получить список записей.';
        } finally {
            loading = false;
            body.removeAttribute('aria-busy');
            dialog.querySelector('[data-lookup-prev]').disabled = currentPage <= 1;
            dialog.querySelector('[data-lookup-next]').disabled = currentPage >= pageCount;
        }
    }

    document.querySelectorAll('[data-open-lookup]').forEach((button) => {
        button.addEventListener('click', () => {
            endpoint = button.dataset.url;
            activeField = button.dataset.field;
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
            hidden.value = choice.dataset.id;
            hidden.dispatchEvent(new Event('change', {bubbles: true}));
            picker.textContent = choice.dataset.label;
        }
        dialog.close();
    });
    searchForm.addEventListener('submit', (event) => { event.preventDefault(); loadRecords(1); });
    dialog.querySelector('[data-lookup-prev]').addEventListener('click', () => loadRecords(currentPage - 1));
    dialog.querySelector('[data-lookup-next]').addEventListener('click', () => loadRecords(currentPage + 1));
})();
