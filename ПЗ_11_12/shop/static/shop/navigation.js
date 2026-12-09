// переключение компактного меню
(() => {
    const menu = document.querySelector('.nav-disclosure');
    if (!menu) return;
    const compact = window.matchMedia('(max-width: 700px)');
    function update() { menu.open = !compact.matches; }
    compact.addEventListener('change', update);
    update();
})();
