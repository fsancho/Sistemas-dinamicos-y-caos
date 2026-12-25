/* La pieza «histograma»: cuánto tiempo pasa una órbita en cada sitio (capítulo «Dónde pasa el tiempo»).

       :::pieza histograma

   Se deja correr la regla r·x·(1 − x) y se apunta en qué trozo está en cada paso. Se elige el comienzo pulsando en la figura.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('histograma', function (div) {
        var r = 4, x0 = 0.3, x, n, C = 60, cajas, ult, e, q, num = window.mesaDinamica.numero;
        function cero() { x = x0; n = 0; ult = []; cajas = new Array(C).fill(0); }
        function anda(k) { for (var i = 0; i < k; i++) { cajas[Math.min(C - 1, Math.floor(x * C))]++; n++; ult.push(x); if (ult.length > 60) { ult.shift(); } x = r * x * (1 - x); } }
        cero(); anda(3000);
        var mesa = window.mesaDinamica(div, {
            alto: function () { return 330; },
            dibujar: function (g, ancho, alto, c) {
                q = {izq: 30, der: ancho - 12, arr: 8, aba: 210, x: [0, 1], y: [0, r === 4 ? 5 : 8], nx: 'x', ny: 'densidad'};
                e = window.mesaDinamica.ejes(g, c, q); window.mesaDinamica.recorta(g, q);
                g.fillStyle = c.acento; g.globalAlpha = 0.75;
                cajas.forEach(function (k, i) { var h = n ? k / n * C : 0; g.fillRect(e.x(i / C) + 0.5, e.y(h), e.x(1 / C) - e.x(0) - 1, q.aba - e.y(h)); }); g.globalAlpha = 1;
                if (r === 4) { g.strokeStyle = c.rojo; g.lineWidth = 2; g.beginPath(); for (var i = 1; i < 400; i++) { var t = i / 400; g.lineTo(e.x(t), e.y(1 / (Math.PI * Math.sqrt(t * (1 - t))))); } g.stroke(); }
                g.restore();
                var p = {izq: 30, der: ancho - 12, arr: 240, aba: alto - 20, x: [0, 60], y: [0, 1], nx: 'los últimos pasos'}, s = window.mesaDinamica.ejes(g, c, p);
                g.fillStyle = c.acento; ult.forEach(function (y, k) { g.beginPath(); g.arc(s.x(k), s.y(y), 2.3, 0, 7); g.fill(); });
                g.fillStyle = c.rojo; g.beginPath(); g.arc(e.x(x0), q.aba, 5, 0, 7); g.fill();
            },
            info: function () {
                var b = cajas.slice(0, C / 10).reduce(function (s, k) { return s + k; }, 0);
                return 'Empezando en <b>' + num(x0, 3) + '</b> con r = ' + num(r, 2) + ', tras ' + n.toLocaleString('es') + ' pasos: el <b>' + num(100 * b / Math.max(1, n), 1) + ' %</b> del tiempo por debajo de 0,1.' + (r === 4 ? '<br>La curva roja no sale de los datos: es la de la teoría.' : '');
            },
            pulsar: function (a) { x0 = Math.round(1000 * Math.max(0.001, Math.min(0.999, e.ax(a)))) / 1000; cero(); anda(3000); },
            mover: function () { anda(Math.max(1, Math.min(2000, Math.round(n / 30)))); return n < 2e6; }, ritmo: 50, seguir: 'Dejar correr',
            botones: [['Desde cero', function () { cero(); anda(1); }], ['r = 4', function () { r = 4; cero(); anda(3000); }], ['r = 3.9', function () { r = 3.9; cero(); anda(3000); }], ['r = 3.6', function () { r = 3.6; cero(); anda(3000); }], ['r = 3.83', function () { r = 3.83; cero(); anda(3000); }]]
        });
        mesa.dibujar();
    });
})();
