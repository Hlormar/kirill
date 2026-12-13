// Списки строятся из текущего каталога. В формах сохраняются исходные идентификаторы.
(() => {
    const data = JSON.parse(document.getElementById("lookup-data").textContent);
    const dialog = document.getElementById("lookup");
    const find = selector => dialog.querySelector(selector);
    const search = find("input");
    const filter = find("[data-filter]");
    const apply = find("[data-apply]");
    const collator = new Intl.Collator("ru", { sensitivity: "base", numeric: true });
    const fold = value => String(value).trim().toLowerCase();
    const genres = new Map(), countries = new Map();
    function entry(map, name) {
        const key = fold(name);
        if (!map.has(key)) map.set(key, {name, artists: 0, albums: 0, styles: new Set()});
        return map.get(key);
    }
    for (const artist of data.artists) {
        const country = entry(countries, artist.country);
        country.artists++;
        country.albums += artist.album_count;
        for (const genre of artist.genres) {
            const style = entry(genres, genre);
            style.artists++;
            country.styles.add(style.name);
        }
    }
    for (const group of data.albumGenres) entry(genres, group._id).albums += group.count;
    const counts = item => [item.name, item.artists, item.albums];
    const config = {
        artist_id: {
            title: "Выбор исполнителя", placeholder: "Имя или псевдоним",
            columns: ["Исполнитель", "Страна", "Жанры", "Альбомов"],
            rows: data.artists.map(a => ({
                value: a.id, cells: [a.name, a.country, a.genres.join(", "), a.album_count],
                search: [a.name, ...(a.aliases || []), a.country, ...a.genres], filters: [countries.get(fold(a.country)).name]
            })),
            filter: "Страна", all: "Все страны"
        },
        country: {
            title: "Выбор страны", placeholder: "Название страны",
            columns: ["Страна", "Исполнителей", "Альбомов"],
            rows: [...countries.values()].map(c => ({
                value: c.name, cells: counts(c), search: [c.name], filters: [...c.styles]
            })),
            filter: "Жанр исполнителя", all: "Все жанры"
        },
        genre: {
            title: "Выбор жанра", placeholder: "Название жанра",
            columns: ["Жанр", "Исполнителей", "Альбомов"],
            rows: [...genres.values()].map(g => ({
                value: g.name, cells: counts(g), search: [g.name],
                filters: [g.artists && "У исполнителей", g.albums && "В альбомах"].filter(Boolean)
            })),
            filter: "Где используется", all: "Везде"
        }
    };

    let current, field, multi, selected, sortIndex, direction, page;
    const pageSize = 8;
    function element(tag, text, className) {
        const node = document.createElement(tag);
        node.textContent = text;
        if (className) node.className = className;
        return node;
    }
    function commit(value) {
        field.value = value;
        field.dispatchEvent(new Event("input", {bubbles: true}));
        field.dispatchEvent(new Event("change", {bubbles: true}));
        dialog.close();
    }
    function updateApply() {
        apply.textContent = "Применить (" + selected.size + ")";
        const length = [...selected.values()].join(", ").length;
        apply.disabled = length > field.maxLength;
        if (apply.disabled) apply.textContent = "Превышен лимит в " + field.maxLength + " символов";
    }
    function renderHead() {
        const head = find("thead tr");
        head.replaceChildren();
        current.columns.forEach((title, i) => {
            const th = element("th", "");
            th.scope = "col";
            const order = sortIndex === i ? direction : 0;
            th.setAttribute("aria-sort", order === 1 ? "ascending" : order === -1 ? "descending" : "none");
            const button = element("button", title + " ", "sort-link");
            button.type = "button";
            button.setAttribute("aria-label", title + ": сортировать по " + (order === 1 ? "убыванию" : "возрастанию"));
            button.append(element("span", order === 1 ? "↑" : order === -1 ? "↓" : "↕"));
            button.addEventListener("click", () => {
                direction = sortIndex === i ? -direction : 1;
                sortIndex = i;
                page = 1;
                renderHead();
                renderRows();
                head.children[i].firstChild.focus();
            });
            th.append(button);
            head.append(th);
        });
        head.append(element("th", "Выбор"));
    }
    function renderRows() {
        const query = fold(search.value);
        const rows = current.rows.filter(row =>
            (!filter.value || row.filters.includes(filter.value)) &&
            (!query || row.search.some(value => fold(value).includes(query)))
        );
        rows.sort((a, b) => {
            const x = a.cells[sortIndex], y = b.cells[sortIndex];
            return direction * (typeof x === "number" ? x - y : collator.compare(x, y));
        });
        const pages = Math.max(1, Math.ceil(rows.length / pageSize));
        const tbody = find("tbody");
        tbody.replaceChildren();
        for (const row of rows.slice((page - 1) * pageSize, page * pageSize)) {
            const tr = tbody.insertRow();
            for (const value of row.cells) tr.insertCell().textContent = value;
            const key = fold(row.value);
            const action = tr.insertCell();
            const button = element("button", "");
            button.type = "button";
            function mark() {
                const active = selected.has(key);
                tr.classList.toggle("picked", active);
                button.className = active ? "pick-row" : "pick-row secondary";
                button.textContent = active ? (multi ? "✓ Выбрано" : "Выбрано") : "Выбрать";
                button.setAttribute("aria-label", (active && multi ? "Убрать " : "Выбрать ") + row.cells[0]);
                if (multi) button.setAttribute("aria-pressed", String(active));
            }
            mark();
            action.append(button);
            tr.addEventListener("click", () => {
                if (!multi) return commit(row.value);
                if (selected.has(key)) selected.delete(key);
                else selected.set(key, row.value);
                mark();
                updateApply();
            });
        }
        if (!rows.length) {
            const cell = tbody.insertRow().insertCell();
            cell.colSpan = current.columns.length + 1;
            cell.textContent = "Ничего не найдено. Измените поиск или сбросьте фильтр.";
            cell.className = "no-results";
        }
        find(".lookup-scroll").scrollTop = 0;
        find("#lookup-count").textContent = "Найдено " + rows.length + " из " + current.rows.length;
        find("[data-page]").textContent = page + " из " + pages;
        find("[data-prev]").disabled = page <= 1;
        find("[data-next]").disabled = page >= pages;
        find(".lookup-pages").hidden = pages <= 1;
        find(".lookup-bottom").hidden = pages <= 1 && !multi;
    }
    function refresh() {
        page = 1;
        renderRows();
    }
    function openPicker(input, name) {
        field = input;
        multi = name === "genres";
        const type = multi ? "genre" : name;
        current = config[type];
        dialog.dataset.lookup = type;
        selected = new Map();
        const values = multi ? input.value.split(",") : [input.value];
        for (const value of values) if (value.trim()) selected.set(fold(value), value.trim());
        search.value = "";
        search.placeholder = current.placeholder;
        find("#lookup-title").textContent = multi ? "Выбор жанров" : current.title;
        find("[data-filter-name]").textContent = current.filter;
        filter.replaceChildren(new Option(current.all, ""));
        const options = new Set(current.rows.flatMap(row => row.filters));
        for (const value of [...options].sort(collator.compare)) filter.add(new Option(value, value));
        apply.hidden = !multi;
        if (multi) updateApply();
        sortIndex = 0;
        direction = 1;
        renderHead();
        refresh();
        dialog.showModal();
        search.focus();
    }
    apply.addEventListener("click", () => commit([...selected.values()].join(", ")));
    find("[data-close]").addEventListener("click", () => dialog.close());
    find("[data-prev]").addEventListener("click", () => { page--; renderRows(); });
    find("[data-next]").addEventListener("click", () => { page++; renderRows(); });
    search.addEventListener("input", refresh);
    filter.addEventListener("change", refresh);
    find("form").addEventListener("submit", event => { event.preventDefault(); refresh(); });
    find("form").addEventListener("reset", () => {
        search.value = filter.value = "";
        sortIndex = 0;
        direction = 1;
        renderHead();
        refresh();
    });

    document.querySelectorAll("[data-picker]").forEach(box => {
        const input = box.querySelector("input,select");
        const button = box.querySelector(".pick-open");
        const clear = box.querySelector(".pick-clear");
        const label = box.querySelector("label");
        const isArtist = input.tagName === "SELECT";
        button.hidden = false;
        if (isArtist) {
            input.hidden = true;
            button.id = input.id + "_button";
            label.htmlFor = button.id;
        }
        function sync() {
            if (clear) clear.hidden = !input.value;
            if (isArtist) {
                button.textContent = input.selectedOptions[0]?.textContent || "Выберите исполнителя";
                button.disabled = !input.options.length;
            }
            button.setAttribute("aria-label", "Выбрать (" + label.textContent + ")" + (isArtist ? ": " + button.textContent : ""));
        }
        sync();
        input.addEventListener("input", sync);
        button.addEventListener("click", () => openPicker(input, box.dataset.picker));
        clear?.addEventListener("click", () => {
            input.value = "";
            input.dispatchEvent(new Event("input", {bubbles: true}));
            input.dispatchEvent(new Event("change", {bubbles: true}));
            (isArtist ? button : input).focus();
        });
    });
})();
