// обновление предпросмотра отчётов
(() => {
    const pending = new Map();
    const status = document.querySelector('.preview-status');
    async function loadPreview(url, targetId, button) {
        pending.get(targetId)?.abort();
        const controller = new AbortController();
        pending.set(targetId, controller);
        const target = document.getElementById(targetId);
        target.setAttribute('aria-busy', 'true');
        if (button) button.disabled = true;
        status.textContent = 'Обновляем предпросмотр…';
        try {
            const response = await fetch(url, {headers: {'X-Requested-With': 'XMLHttpRequest'}, signal: controller.signal});
            if (response.redirected) { window.location.assign(response.url); return; }
            if (!response.ok && response.status !== 400) throw new Error();
            const parsed = new DOMParser().parseFromString(await response.text(), 'text/html');
            const section = parsed.getElementById(targetId);
            if (!section) throw new Error();
            target.replaceWith(section);
            const form = document.querySelector(`.report-form[data-preview-target="${targetId}"]`);
            const range = section.querySelector('[data-range-result]');
            if (range) form?.querySelector('[data-range-result]')?.replaceWith(range.cloneNode(true));
            const message = range?.querySelector('.range-message');
            status.textContent = response.ok ? (message && !message.hidden ? message.textContent : 'Предпросмотр обновлён.') : 'Исправьте условия отбора.';
            if (!button || !message || message.hidden) section.scrollIntoView({behavior: 'smooth', block: 'start'});
        } catch (error) {
            if (error.name !== 'AbortError') status.textContent = 'Не удалось обновить предпросмотр. Попробуйте ещё раз.';
        } finally {
            if (pending.get(targetId) === controller) {
                document.getElementById(targetId)?.removeAttribute('aria-busy');
                pending.delete(targetId);
            }
            if (button) button.disabled = false;
        }
    }
    document.addEventListener('submit', event => {
        const button = event.submitter;
        if (!button?.hasAttribute('data-preview')) return;
        event.preventDefault();
        const form = event.target;
        const url = new URL(button.formAction);
        url.search = new URLSearchParams(new FormData(form)).toString();
        loadPreview(url, form.dataset.previewTarget, button);
    });
    document.addEventListener('click', event => {
        const link = event.target.closest('.dataset .pagination a');
        if (!link || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
        event.preventDefault();
        loadPreview(link.href, link.closest('.dataset').id);
    });
})();
