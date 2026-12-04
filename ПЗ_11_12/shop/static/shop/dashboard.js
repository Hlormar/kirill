// построение диаграмм
(() => {
    const node = document.getElementById("dashboard-data");
    if (!node) return;
    const data = JSON.parse(node.textContent);
    const rubles = new Intl.NumberFormat("ru-RU", {style: "currency", currency: "RUB", maximumFractionDigits: 0});
    const numbers = new Intl.NumberFormat("ru-RU");
    Chart.defaults.font.family = "Inter, system-ui, sans-serif";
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
                labels: data.payments.labels,
                datasets: [{data: data.payments.values, backgroundColor: ["#2c7862", "#dfb458"], borderWidth: 4, borderColor: "#fff", hoverOffset: 6}],
            },
            options: {
                responsive: true, maintainAspectRatio: false, cutout: "74%",
                plugins: {tooltip: {callbacks: {label: context => context.label + ": " + numbers.format(context.parsed) + " продаж"}}},
            },
        });
    }

    const products = document.getElementById("products-chart");
    if (products) {
        new Chart(products, {
            type: "bar",
            data: {
                labels: data.products.labels.map(label => label.length > 29 ? label.slice(0, 28) + "…" : label),
                datasets: [{data: data.products.values, backgroundColor: ["#2c7862", "#448d75", "#60a18a", "#86b7a4", "#aecdbf"], borderRadius: 5, barThickness: 22}],
            },
            options: {
                indexAxis: "y", responsive: true, maintainAspectRatio: false,
                plugins: {tooltip: {callbacks: {
                    title: contexts => data.products.labels[contexts[0].dataIndex],
                    label: context => rubles.format(context.parsed.x),
                }}},
                scales: {
                    y: {grid: {display: false}, ticks: {font: {size: 11}}},
                    x: {beginAtZero: true, grid: {color: "#eaf0ec"}, ticks: {maxTicksLimit: 4, callback: value => numbers.format(value) + " ₽"}},
                },
            },
        });
    }
})();
