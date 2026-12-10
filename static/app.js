// управление формами треков
const trackContainer = document.getElementById("tracks");
if (trackContainer) {
    function renumberTracks() {
        const rows = trackContainer.querySelectorAll(".track-edit");
        rows.forEach((row, index) => {
            row.querySelector(".track-index").textContent = index + 1;
            row.querySelectorAll("input").forEach(input => {
                const field = input.dataset.name || input.name.split("-").pop();
                input.name = `tracks-${index}-${field}`;
                input.id = `id_${input.name}`;
                input.closest("label").htmlFor = input.id;
            });
            row.querySelector(".remove-track").disabled = rows.length === 1;
            row.querySelector(".remove-track").setAttribute("aria-label", `Удалить трек ${index + 1}`);
        });
        document.getElementById("id_tracks-TOTAL_FORMS").value = rows.length;
        const initial = document.getElementById("id_tracks-INITIAL_FORMS");
        initial.value = Math.min(Number(initial.value), rows.length);
        document.getElementById("add-track").disabled = rows.length >= 100;
    }
    document.getElementById("add-track").addEventListener("click", () => {
        const template = document.getElementById("track-template");
        trackContainer.append(template.content.cloneNode(true));
        renumberTracks();
        trackContainer.lastElementChild.querySelector("input").focus();
    });
    trackContainer.addEventListener("click", event => {
        const button = event.target.closest(".remove-track");
        if (button && trackContainer.children.length > 1) {
            button.closest(".track-edit").remove();
            renumberTracks();
        }
    });
    renumberTracks();
}

const typeSelect = document.getElementById("id_document_type");
if (typeSelect) {
    function showFilters() {
        document.getElementById("id_artist_id").closest("label").hidden = typeSelect.value !== "albums";
        document.getElementById("id_country").closest("label").hidden = typeSelect.value !== "artists";
    }
    typeSelect.addEventListener("change", showFilters);
    showFilters();
}
document.querySelectorAll("[data-print]").forEach(button => {
    button.addEventListener("click", () => window.print());
});
