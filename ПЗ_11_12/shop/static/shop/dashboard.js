// переключение панелей и фильтров
(() => {
    const compact = window.matchMedia('(max-width: 1100px), (max-height: 560px)');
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
    }
    function layout() {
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
})();
// построение диаграмм
(() => {
    const node = document.getElementById("dashboard-data");
    if (!node) return;
    const data = JSON.parse(node.textContent);
    // Keep pagination and sort state in the PDF link so export matches the open charts.
    const exportLink = document.querySelector('.statistics-actions a[href*="dashboard/export"]');
    const query = new URLSearchParams(window.location.search);
    function updateExportUrl(name, value) {
        if (!exportLink) return;
        query.set(name, value);
        const url = new URL(exportLink.href, window.location.origin);
        query.forEach((item, key) => url.searchParams.set(key, item));
        exportLink.href = url.toString();
    }
    const rubles = new Intl.NumberFormat("ru-RU", {style: "currency", currency: "RUB", maximumFractionDigits: 0});
    const numbers = new Intl.NumberFormat("ru-RU");
    // Подписи оси X считает сервер (reports.tick_indexes), поэтому PDF и страница совпадают.
    function axisTicks(labels, ticks) {
        const shown = new Set(ticks && ticks.length ? ticks : labels.map((_, index) => index));
        return {autoSkip: false, maxRotation: 0, minRotation: 0,
                callback: (_, index) => shown.has(index) ? labels[index] : null};
    }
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
                    x: {grid: {display: false}, ticks: axisTicks(data.revenue.labels, data.revenue.ticks)},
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
        const previous = document.querySelector("[data-products-prev]");
        const next = document.querySelector("[data-products-next]");
        const counter = document.querySelector("[data-products-page]");
        const sort = document.querySelector("[data-products-sort]");
        const pageSize = 5;
        let page = Number(counter.value) || 1;
        let descending = query.get("dash-products-order") !== "asc";
        let productChart;
        function renderProducts() {
            const indexes = data.products.labels.map((_, index) => index).sort((left, right) => {
                const difference = data.products.values[right] - data.products.values[left];
                return descending ? difference : -difference;
            });
            const pages = Math.max(1, Math.ceil(indexes.length / pageSize));
            // Sorting must keep the currently opened page; clamp only invalid values.
            page = Math.max(1, Math.min(page, pages));
            const visible = indexes.slice((page - 1) * pageSize, page * pageSize);
            productChart?.destroy();
            productChart = new Chart(products, {
                type: "bar",
                data: {
                    labels: visible.map(index => data.products.labels[index].length > 18 ? data.products.labels[index].slice(0, 17) + "…" : data.products.labels[index]),
                    datasets: [{data: visible.map(index => data.products.values[index]), backgroundColor: ["#2c7862", "#448d75", "#60a18a", "#86b7a4", "#aecdbf"], borderRadius: 5, maxBarThickness: 22}],
                },
                options: {
                    indexAxis: "y", responsive: true, maintainAspectRatio: false,
                    plugins: {tooltip: {callbacks: {
                        title: contexts => data.products.labels[visible[contexts[0].dataIndex]],
                        label: context => rubles.format(context.parsed.x),
                    }}},
                    scales: {
                        y: {grid: {display: false}, ticks: {font: {size: 10}}},
                        x: {beginAtZero: true, grid: {color: "#eaf0ec"}, ticks: {maxTicksLimit: 4, callback: value => numbers.format(value) + " ₽"}},
                    },
                },
            });
            previous.disabled = page === 1;
            next.disabled = page === pages;
            counter.max = pages;
            counter.value = page;
            document.querySelector("[data-products-pages]").textContent = pages;
            updateExportUrl("dash-products-page", page);
            updateExportUrl("dash-products-order", descending ? "desc" : "asc");
            sort.setAttribute("aria-label", descending ? "Сортировать категории по возрастанию" : "Сортировать категории по убыванию");
        }
        previous.addEventListener("click", () => { page = Math.max(1, page - 1); renderProducts(); });
        next.addEventListener("click", () => { page += 1; renderProducts(); });
        counter.addEventListener("change", () => { page = Math.trunc(Number(counter.value)) || 1; renderProducts(); });
        sort.addEventListener("click", () => { descending = !descending; renderProducts(); });
        renderProducts();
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
                            return `${context.dataset.label.split(" · ")[0]}: ${numbers.format(context.parsed.y)}${context.datasetIndex === 1 && sales ? ` · ${percent}% от продаж` : ""}`;
                        },
                    }},
                },
                scales: {
                    x: {grid: {display: false}, ticks: axisTicks(data.activity.labels, data.activity.ticks)},
                    y: {beginAtZero: true, grid: {color: "#eaf0ec"}, ticks: {precision: 0, callback: value => numbers.format(value)}},
                },
            },
        });
    }

    const employees = document.getElementById("employees-chart");
    if (employees) {
        const previous = document.querySelector("[data-employees-prev]");
        const next = document.querySelector("[data-employees-next]");
        const counter = document.querySelector("[data-employees-page]");
        const sort = document.querySelector("[data-employees-sort]");
        const pageSize = 5;
        let page = Number(counter.value) || 1;
        let descending = query.get("dash-employees-order") !== "asc";
        let employeeChart;
        function renderEmployees() {
            const indexes = data.employees.labels.map((_, index) => index).sort((left, right) => {
                const difference = data.employees.values[right] - data.employees.values[left];
                return descending ? difference : -difference;
            });
            const pages = Math.max(1, Math.ceil(indexes.length / pageSize));
            // Sorting must keep the currently opened page; clamp only invalid values.
            page = Math.max(1, Math.min(page, pages));
            const visible = indexes.slice((page - 1) * pageSize, page * pageSize);
            employeeChart?.destroy();
            employeeChart = new Chart(employees, {
                type: "bar",
                data: {
                    labels: visible.map(index => data.employees.labels[index].length > 24 ? data.employees.labels[index].slice(0, 23) + "…" : data.employees.labels[index]),
                    datasets: [{label: "Количество продаж", data: visible.map(index => data.employees.values[index]), backgroundColor: ["#2c7862", "#448d75", "#60a18a", "#86b7a4", "#aecdbf"], borderRadius: 5, maxBarThickness: 22}],
                },
                options: {
                    indexAxis: "y", responsive: true, maintainAspectRatio: false,
                    plugins: {tooltip: {callbacks: {
                        title: contexts => data.employees.labels[visible[contexts[0].dataIndex]],
                        label: context => `${numbers.format(context.parsed.x)} продаж`,
                    }}},
                    scales: {
                        y: {grid: {display: false}, ticks: {font: {size: 10}}},
                        x: {beginAtZero: true, grid: {color: "#eaf0ec"}, ticks: {maxTicksLimit: 4, callback: value => numbers.format(value)}},
                    },
                },
            });
            previous.disabled = page === 1;
            next.disabled = page === pages;
            counter.max = pages;
            counter.value = page;
            document.querySelector("[data-employees-pages]").textContent = pages;
            updateExportUrl("dash-employees-page", page);
            updateExportUrl("dash-employees-order", descending ? "desc" : "asc");
            sort.setAttribute("aria-label", descending ? "Сортировать сотрудников по возрастанию" : "Сортировать сотрудников по убыванию");
        }
        previous.addEventListener("click", () => { page = Math.max(1, page - 1); renderEmployees(); });
        next.addEventListener("click", () => { page += 1; renderEmployees(); });
        counter.addEventListener("change", () => { page = Math.trunc(Number(counter.value)) || 1; renderEmployees(); });
        sort.addEventListener("click", () => { descending = !descending; renderEmployees(); });
        renderEmployees();
    }
})();
