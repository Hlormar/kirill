// переключение панелей и фильтров
(() => {
    const compact = window.matchMedia('(max-width: 1100px), (max-height: 560px)');
    const disclosure = document.querySelector('.filters-disclosure');
    const tabs = Array.from(document.querySelectorAll('[data-panel]'));
    const panels = Array.from(document.querySelectorAll('.dashboard-grid > .card'));
    function selectPanel(id, focus = false) {
        tabs.forEach(tab => {
            const selected = tab.dataset.panel === id;
            tab.setAttribute('aria-selected', String(selected));
            tab.tabIndex = selected ? 0 : -1;
            if (selected && focus) tab.focus();
        });
        panels.forEach(panel => {
            const selected = panel.id === id;
            panel.classList.toggle('is-active', selected);
            if (compact.matches) panel.setAttribute('aria-hidden', String(!selected));
            else panel.removeAttribute('aria-hidden');
        });
        requestAnimationFrame(showStock);
    }
    function layout() {
        if (disclosure) disclosure.open = !compact.matches || disclosure.hasAttribute('data-has-errors');
        selectPanel(tabs.find(tab => tab.getAttribute('aria-selected') === 'true')?.dataset.panel || 'revenue-panel');
    }
    tabs.forEach((tab, i) => {
        tab.addEventListener('click', () => selectPanel(tab.dataset.panel));
        tab.addEventListener('keydown', event => {
            let index;
            if (event.key === 'ArrowRight') index = (i + 1) % tabs.length;
            if (event.key === 'ArrowLeft') index = (i + tabs.length - 1) % tabs.length;
            if (event.key === 'Home') index = 0;
            if (event.key === 'End') index = tabs.length - 1;
            if (index !== undefined) { event.preventDefault(); selectPanel(tabs[index].dataset.panel, true); }
        });
    });
    compact.addEventListener('change', layout);
    layout();
    const rows = Array.from(document.querySelectorAll('[data-stock-row]'));
    const previous = document.querySelector('[data-stock-prev]');
    const next = document.querySelector('[data-stock-next]');
    const counter = document.querySelector('[data-stock-page]');
    const stockWrapper = document.querySelector('.stock-table-wrapper');
    let page = 0;
    let pageSize = 5;
    function showStock() {
        if (stockWrapper?.clientHeight && rows.length) {
            const header = stockWrapper.querySelector('thead').getBoundingClientRect().height;
            const rowHeight = rows.find(row => !row.hidden)?.getBoundingClientRect().height || 24;
            pageSize = Math.max(1, Math.min(5, Math.floor((stockWrapper.clientHeight - header) / rowHeight)));
        }
        page = Math.min(page, Math.max(0, Math.ceil(rows.length / pageSize) - 1));
        const start = page * pageSize;
        rows.forEach((row, i) => { row.hidden = i < start || i >= start + pageSize; });
        if (previous) previous.disabled = page === 0;
        if (next) next.disabled = start + pageSize >= rows.length;
        if (counter) counter.textContent = `${start + 1}–${Math.min(start + pageSize, rows.length)} из ${rows.length}`;
    }
    previous?.addEventListener('click', () => { page--; showStock(); });
    next?.addEventListener('click', () => { page++; showStock(); });
    if (rows.length) showStock();
    if (stockWrapper) new ResizeObserver(showStock).observe(stockWrapper);
})();
// построение диаграмм
(() => {
    const node = document.getElementById("dashboard-data");
    if (!node) return;
    const data = JSON.parse(node.textContent);
    const rubles = new Intl.NumberFormat("ru-RU", {style: "currency", currency: "RUB", maximumFractionDigits: 0});
    const numbers = new Intl.NumberFormat("ru-RU");
    Chart.defaults.font.family = "Inter, system-ui, sans-serif";
    Chart.defaults.font.size = 10;
    Chart.defaults.color = "#53665c";
    Chart.defaults.plugins.legend.display = false;
    Chart.defaults.plugins.tooltip.backgroundColor = "#183b31";
    Chart.defaults.plugins.tooltip.padding = 12;

    const revenue = document.getElementById("revenue-chart");
    if (revenue) {
        new Chart(revenue, {
            type: "line",
            data: {
                labels: data.revenue.labels,
                datasets: [{
                    label: "Выручка", data: data.revenue.values,
                    borderColor: "#2c7862", backgroundColor: "rgba(44,120,98,0.12)",
                    fill: true, tension: 0.25, borderWidth: 2.5, pointRadius: 3, pointHoverRadius: 6,
                }],
            },
            options: {
                responsive: true, maintainAspectRatio: false,
                interaction: {intersect: false, mode: "index"},
                plugins: {tooltip: {callbacks: {label: context => rubles.format(context.parsed.y)}}},
                scales: {
                    x: {grid: {display: false}, ticks: {maxTicksLimit: 8}},
                    y: {beginAtZero: true, grid: {color: "#eaf0ec"}, ticks: {callback: value => numbers.format(value) + " ₽"}},
                },
            },
        });
    }

    const payments = document.getElementById("payments-chart");
    if (payments) {
        new Chart(payments, {
            type: "doughnut",
            data: {
                labels: data.returns.labels,
                datasets: [{data: data.returns.values, backgroundColor: ["#2c7862", "#dfb458"], borderWidth: 4, borderColor: "#fff", hoverOffset: 6}],
            },
            options: {
                responsive: true, maintainAspectRatio: false, cutout: "74%",
                plugins: {tooltip: {callbacks: {label: context => context.label + ": " + numbers.format(context.parsed) + (context.dataIndex ? " возвратов" : " продаж")}}},
            },
        });
    }

    const products = document.getElementById("products-chart");
    if (products) {
        new Chart(products, {
            type: "bar",
            data: {
                labels: data.products.labels.map(label => label.length > 18 ? label.slice(0, 17) + "…" : label),
                datasets: [{data: data.products.values, backgroundColor: ["#2c7862", "#448d75", "#60a18a", "#86b7a4", "#aecdbf"], borderRadius: 5, barThickness: 22}],
            },
            options: {
                indexAxis: "y", responsive: true, maintainAspectRatio: false,
                plugins: {tooltip: {callbacks: {
                    title: contexts => data.products.labels[contexts[0].dataIndex],
                    label: context => rubles.format(context.parsed.x),
                }}},
                scales: {
                    y: {grid: {display: false}, ticks: {font: {size: 10}}},
                    x: {beginAtZero: true, grid: {color: "#eaf0ec"}, ticks: {maxTicksLimit: 4, callback: value => numbers.format(value) + " ₽"}},
                },
            },
        });
    }

    const activity = document.getElementById("activity-chart");
    if (activity) {
        new Chart(activity, {
            type: "bar",
            data: {
                labels: data.activity.labels,
                datasets: [
                    {
                        label: `Продажи · ${numbers.format(data.activity.total_sales)}`,
                        data: data.activity.sales,
                        backgroundColor: "rgba(44,120,98,0.45)",
                        borderColor: "#2c7862",
                        borderWidth: 1,
                        order: 2,
                    },
                    {
                        label: `Возвраты · ${numbers.format(data.activity.total_returns)}`,
                        data: data.activity.returns,
                        backgroundColor: "rgba(186,98,87,0.78)",
                        borderColor: "#ba6257",
                        borderWidth: 1,
                        barPercentage: 0.52,
                        categoryPercentage: 0.82,
                        order: 1,
                    },
                ],
            },
            options: {
                responsive: true,
                maintainAspectRatio: false,
                interaction: {intersect: false, mode: "index"},
                plugins: {
                    legend: {display: true, position: "bottom", labels: {boxWidth: 10, usePointStyle: true}},
                    tooltip: {callbacks: {
                        label: context => {
                            const sales = data.activity.sales[context.dataIndex];
                            const returns = data.activity.returns[context.dataIndex];
                            const percent = sales ? (returns * 100 / sales).toFixed(1) : "0.0";
                            return `${context.dataset.label.split(" · ")[0]}: ${numbers.format(context.parsed.y)}${context.datasetIndex === 1 ? ` · ${percent}% от продаж` : ""}`;
                        },
                    }},
                },
                scales: {
                    x: {grid: {display: false}, ticks: {maxTicksLimit: 10}},
                    y: {beginAtZero: true, grid: {color: "#eaf0ec"}, ticks: {precision: 0, callback: value => numbers.format(value)}},
                },
            },
        });
    }
})();
