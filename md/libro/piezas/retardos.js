/* La pieza «retardos»: una serie y su retrato (capítulo «¿Azar o regla?»).

       :::pieza retardos

   Arriba, la serie; abajo, cada valor frente al de k pasos antes.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('retardos', function (div) {
        var N = 1500, k = 1, ruido = 0, cual = 'A', s, z, al, num = window.mesaDinamica.numero;
        function gauss() { return Math.sqrt(-2 * Math.log(1 - al())) * Math.cos(2 * Math.PI * al()); }
        function hace() {
            al = window.mesaDinamica.fijo(11); var x = 0.31, y = 0.1, i, t; s = [];
            for (i = 0; i < N + 50; i++) {
                if (cual === 'A') { x = 4 * x * (1 - x); t = x; } else if (cual === 'B') { t = Math.pow(Math.sin(Math.PI * al() / 2), 2); }
                else { var u = 1 - 1.4 * x * x + y; y = 0.3 * x; x = u; t = (x + 1.3) / 2.6; }
                if (i >= 50) { s.push(t); }
            }
            z = s.map(function (v) { return v + ruido * gauss(); });
        }
        hace();
        var mesa = window.mesaDinamica(div, {
            alto: function () { return 430; },
            dibujar: function (g, ancho, alto, c) {
                var M = window.mesaDinamica, q = {izq: 34, der: ancho - 10, arr: 8, aba: 110, x: [0, 80], y: [-0.1, 1.1], nx: 'paso'}, e = M.ejes(g, c, q); M.recorta(g, q);
                g.strokeStyle = c.acento; g.lineWidth = 1.2; g.beginPath(); for (var i = 0; i <= 80; i++) { g.lineTo(e.x(i), e.y(z[i])); } g.stroke(); g.restore();
                var L = Math.min(260, ancho - 50), p = {izq: (ancho - L) / 2, der: (ancho + L) / 2, arr: 145, aba: 145 + L, x: [-0.1, 1.1], y: [-0.1, 1.1], nx: 'un valor', ny: k === 1 ? 'el siguiente' : 'el de ' + k + ' pasos después'}, u = M.ejes(g, c, p); M.recorta(g, p);
                g.fillStyle = c.acento; g.globalAlpha = 0.6; for (i = 0; i + k < N; i++) { g.fillRect(u.x(z[i]) - 1, u.y(z[i + k]) - 1, 2, 2); } g.restore(); g.globalAlpha = 1;
            },
            info: function () { return 'Serie <b>' + cual + '</b>, ' + N.toLocaleString('es') + ' valores. Cada punto, un valor y el de ' + (k === 1 ? 'un paso' : k + ' pasos') + ' después.'; },
            deslizadores: [['pasos de retraso', 1, 8, 1, 1, function (v) { k = v; }], ['ruido', 0, 0.3, 0.01, 0, function (v) { ruido = v; hace(); }]],
            botones: ['A', 'B', 'C'].map(function (l) { return ['Serie ' + l, function () { cual = l; hace(); }]; })
        });
        mesa.dibujar();
    });
})();
