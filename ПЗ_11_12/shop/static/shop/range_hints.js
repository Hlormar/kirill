// подсказки о границах данных рядом с фильтрами
document.addEventListener('input', event => {
    if (event.target.tagName === 'SELECT') return;
    const form = event.target.closest('.report-form, .dashboard-filters');
    if (!form) return;
    const hint = form.querySelector('[data-range-result]');
    if (!hint) return;
    const message = hint.querySelector('.range-message');
    const dateStart = form.querySelector('input[type="date"]');
    const numeric = !dateStart;
    const start = dateStart || form.elements.min_total;
    const end = numeric ? form.elements.max_total : form.querySelectorAll('input[type="date"]')[1];
    const value = raw => raw === '' ? null : numeric ? Number(raw) : Date.parse(raw);
    const [low, high, from, to] = [hint.dataset.low, hint.dataset.high, start.value, end.value].map(value);
    let warning = '';
    if (low === null || high === null) warning = hint.dataset.emptyMessage;
    else if (from !== null && to !== null && from > to) {
        warning = 'Начало диапазона не может быть больше конца.';
        if (from > high || to < low) warning += ' Выбранная дата выходит за пределы доступных данных.';
    }
    else if ((from !== null && from > high) || (to !== null && to < low)) warning = hint.dataset.emptyMessage;
    else if ((from !== null && from < low) || (to !== null && to > high)) warning = hint.dataset.partialMessage;
    message.textContent = warning;
    message.hidden = !warning;
});
