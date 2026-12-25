/* La pieza «henon»: ampliar el atractor de Hénon (capítulo «Estirar y doblar»).

       :::pieza henon

   Se pulsa en un sitio y se amplía seis veces; los puntos se siguen calculando dentro del recuadro.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('henon', function (div) {
        var a = 1.4, b = 0.3, v, x, y, pts, n, e, todo = [-1.5, 1.5, -0.45, 0.45];
        function cero(w) { v = w; x = 0.1; y = 0.1; pts = []; n = 0; for (var i = 0; i < 100; i++) { un(); } anda(40000); }
        function un() { var u = 1 - a * x * x + y; y = b * x; x = u; if (!(Math.abs(x) < 10)) { x = 0.1; y = 0.1; } }
        function anda(k) { for (var i = 0; i < k && pts.length < 30000; i++) { un(); n++; if (x > v[0] && x < v[1] && y > v[2] && y < v[3]) { pts.push([x, y]); } } }
        cero(todo);
        var mesa = window.mesaDinamica(div, {
            alto: function (ancho) { return Math.min(360, ancho * 0.75); },
            dibujar: function (g, ancho, alto, c) {
                var q = {izq: 10, der: ancho - 10, arr: 8, aba: alto - 8, x: [v[0], v[1]], y: [v[2], v[3]], nx: null}; e = window.mesaDinamica.ejes(g, c, q); window.mesaDinamica.recorta(g, q);
                g.fillStyle = c.acento; pts.forEach(function (p) { g.fillRect(e.x(p[0]) - 0.6, e.y(p[1]) - 0.6, 1.2, 1.2); }); g.restore();
            },
            info: function () { return 'Aumentos: <b>' + Math.round(3 / (v[1] - v[0])).toLocaleString('es') + '</b>. ' + pts.length.toLocaleString('es') + ' puntos a la vista, de ' + n.toLocaleString('es') + ' calculados. Pulsa sobre el dibujo para ampliar.'; },
            pulsar: function (px, py) { var X = e.ax(px), Y = e.ay(py), w = (v[1] - v[0]) / 12, h = (v[3] - v[2]) / 12; if (w < 1e-7) { return; } cero([X - w, X + w, Y - h, Y + h]); anda(400000); if (mesa) { mesa.dibujar(); } },
            mover: function () { anda(300000); return pts.length < 30000 && n < 3e8; }, ritmo: 60, seguir: 'Más puntos',
            botones: [['Entero', function () { cero(todo); }], ['Un buen sitio', function () { cero([0.55, 0.7, 0.16, 0.21]); anda(400000); }], ['Más cerca', function () { cero([0.622, 0.64, 0.185, 0.191]); anda(2000000); }]]
        });
        mesa.dibujar();
    });
})();
