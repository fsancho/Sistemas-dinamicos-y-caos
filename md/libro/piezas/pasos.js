/* La pieza «pasos»: el café que se enfría, calculado a pasos (capítulo «Un paso demasiado largo»).

       :::pieza pasos

   La curva exacta y la quebrada del método de Euler (o de Runge–Kutta), con el paso que se elija.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('pasos', function (div) {
        var h = 6, k = 0.1, rk = false, num = window.mesaDinamica.numero;
        function f(T) { return -k * (T - 20); }
        function paso(T) { if (!rk) { return T + h * f(T); } var a = f(T), b = f(T + h * a / 2), c = f(T + h * b / 2), d = f(T + h * c); return T + h * (a + 2 * b + 2 * c + d) / 6; }
        var mesa = window.mesaDinamica(div, {
            alto: function () { return 300; },
            dibujar: function (g, ancho, alto, c) {
                var q = {izq: 40, der: ancho - 12, arr: 10, aba: alto - 30, x: [0, 120], y: [-60, 120], nx: 'minutos', ny: 'grados'}, e = window.mesaDinamica.ejes(g, c, q), i, T = 90;
                window.mesaDinamica.recorta(g, q);
                g.strokeStyle = c.gris; g.setLineDash([4, 4]); g.beginPath(); g.moveTo(q.izq, e.y(20)); g.lineTo(q.der, e.y(20)); g.stroke(); g.setLineDash([]);
                g.strokeStyle = c.acento; g.lineWidth = 2; g.beginPath(); for (i = 0; i <= 120; i++) { g.lineTo(e.x(i), e.y(20 + 70 * Math.exp(-k * i))); } g.stroke();
                g.strokeStyle = c.rojo; g.fillStyle = c.rojo; g.lineWidth = 1.5; g.beginPath(); for (i = 0; i * h <= 120 + h; i++) { g.lineTo(e.x(i * h), e.y(T)); T = paso(T); } g.stroke();
                T = 90; for (i = 0; i * h <= 120; i++) { g.beginPath(); g.arc(e.x(i * h), e.y(T), 3, 0, 7); g.fill(); T = paso(T); }
                g.restore();
            },
            info: function () {
                var m = (paso(120) - 20) / 100, r = Math.abs(m) > 1.0001 ? '<b>se dispara</b>' : Math.abs(Math.abs(m) - 1) < 1e-4 ? 'oscila sin fin' : m < -1e-9 ? 'oscila y se calma' : 'baja sin pasarse';
                return 'Pasos de <b>' + num(h, 1) + '</b> minutos, con ' + (rk ? 'Runge–Kutta' : 'Euler') + ': en cada uno, la diferencia con la habitación se multiplica por <b>' + num(m, 3) + '</b>; ' + r + '.<br>En azul, la temperatura exacta; en rojo, la calculada.';
            },
            deslizadores: [['paso (minutos)', 0.5, 32, 0.5, 6, function (v) { h = v; }]],
            botones: [['Euler', function () { rk = false; }], ['Runge–Kutta', function () { rk = true; }], ['paso 10', function () { h = 10; mesa.poner(0, 10); }], ['paso 20', function () { h = 20; mesa.poner(0, 20); }], ['paso 25', function () { h = 25; mesa.poner(0, 25); }]]
        });
        mesa.dibujar();
    });
})();
