/* La pieza «vueltas»: las potencias de un número, dando vueltas a un círculo (capítulo «Dar vueltas sin repetir»).

       :::pieza vueltas

   Cada paso gira siempre lo mismo, log₁₀ b de vuelta; el sector donde se cae es la primera cifra de bⁿ.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('vueltas', function (div) {
        var L = function (x) { return Math.log(x) / Math.LN10; };
        var casos = {'2': [L(2), '2'], '3': [L(3), '3'], '5': [L(5), '5'], '10': [1, '10'], 'r': [0.25, '⁴√10']};
        var cual = '2', n = 12;
        function cifra(k) { var t = (k * casos[cual][0] + 1e-12) % 1; return Math.min(9, Math.floor(Math.pow(10, t) + 1e-9)); }
        var mesa = window.mesaDinamica(div, {
            alto: function (ancho) { return Math.min(ancho, 330); },
            dibujar: function (g, ancho, alto, c) {
                var R = Math.min(alto / 2 - 22, ancho * 0.24), X = R + 24, Y = alto / 2, d, k, a;
                var ang = function (t) { return 2 * Math.PI * t - Math.PI / 2; };
                g.font = '13px sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle';
                for (d = 1; d <= 9; d++) {
                    g.beginPath(); g.moveTo(X, Y); g.arc(X, Y, R, ang(L(d)), ang(L(d + 1))); g.closePath();
                    g.fillStyle = c.acento; g.globalAlpha = d % 2 ? 0.13 : 0.04; g.fill(); g.globalAlpha = 1;
                    a = ang((L(d) + L(d + 1)) / 2); g.fillStyle = c.texto; g.fillText(d, X + (R + 13) * Math.cos(a), Y + (R + 13) * Math.sin(a));
                }
                var veces = new Array(10).fill(0);
                for (k = 1; k <= n; k++) { a = ang(k * casos[cual][0]); veces[cifra(k)]++; g.fillStyle = c.acento; g.globalAlpha = n > 200 ? 0.5 : 0.9; g.beginPath(); g.arc(X + R * Math.cos(a), Y + R * Math.sin(a), n > 200 ? 2 : 3.5, 0, 7); g.fill(); }
                g.globalAlpha = 1; a = ang(n * casos[cual][0]); g.strokeStyle = c.rojo; g.lineWidth = 2; g.beginPath(); g.moveTo(X, Y); g.lineTo(X + R * Math.cos(a), Y + R * Math.sin(a)); g.stroke();
                g.fillStyle = c.rojo; g.beginPath(); g.arc(X + R * Math.cos(a), Y + R * Math.sin(a), 5, 0, 7); g.fill();
                var x0 = X + R + 48, w = ancho - x0 - 46, y, tope = Math.max(0.35, Math.max.apply(null, veces) / Math.max(1, n));
                for (d = 1; d <= 9; d++) {
                    y = Y - R + (d - 0.5) * 2 * R / 9; g.fillStyle = c.texto; g.textAlign = 'right'; g.fillText(d, x0 - 7, y);
                    g.fillStyle = c.acento; g.globalAlpha = 0.75; g.fillRect(x0, y - R / 13, w * veces[d] / n / tope, 2 * R / 13); g.globalAlpha = 1;
                    g.fillStyle = c.rojo; g.fillRect(x0 + w * (L(d + 1) - L(d)) / tope - 1, y - R / 10, 2, R / 5);
                    g.fillStyle = c.texto; g.textAlign = 'left'; g.font = '11px sans-serif'; g.fillText(Math.round(1000 * veces[d] / n) / 10 + ' %', x0 + w * Math.max(veces[d] / n, L(d + 1) - L(d)) / tope + 5, y); g.font = '13px sans-serif';
                }
            },
            info: function () {
                return 'Las primeras <b>' + n + '</b> potencias de ' + casos[cual][1] + '. La última empieza por <b>' + cifra(n) + '</b>. Cada paso gira ' + window.mesaDinamica.numero(casos[cual][0], 4) + ' de vuelta.<br>En rojo, en las barras, lo que ocupa el sector de cada cifra.';
            },
            deslizadores: [['potencias', 1, 1000, 1, 12, function (v) { n = v; }]],
            botones: [['Otra más', function () { n = Math.min(1000, n + 1); mesa.poner(0, n); }]].concat(['2', '3', '5', '10', 'r'].map(function (k) { return ['de ' + casos[k][1], function () { cual = k; }]; }))
        });
        mesa.dibujar();
    });
})();
