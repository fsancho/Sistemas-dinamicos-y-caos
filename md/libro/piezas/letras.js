/* La pieza «letras»: la lista de letras que se quiera, y el punto que la dibuja (capítulo «Escribirlo con dos letras»).

       :::pieza letras

   Se escriben letras: I si el punto tiene que estar en la mitad izquierda (menos de 1/2) y D si en la derecha. La pieza calcula dónde
   hay que empezar para que la regla 4x(1 − x) pase por esas mitades, y lo dibuja.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('letras', function (div) {
        var P = 'DIDDIIDIIDDD', num = window.mesaDinamica.numero, azar = Math.random;
        function trozo(p) { var a = 0, b = 1; for (var k = p.length - 1; k >= 0; k--) { if (p[k] === 'I') { a = a / 2; b = b / 2; } else { var t = 1 - b / 2; b = 1 - a / 2; a = t; } } return [a, b]; }
        function s2(t) { var s = Math.sin(Math.PI * t / 2); return s * s; }
        var mesa = window.mesaDinamica(div, {
            alto: function () { return 330; },
            dibujar: function (g, ancho, alto, c) {
                var n = P.length, izq = 30, der = ancho - 12, L = der - izq, filas = Math.min(5, n);
                // los trozos de comienzos que van quedando, ampliados
                for (var k = 0; k <= filas; k++) {
                    var t = trozo(P.slice(0, k)), y = 12 + k * 17;
                    g.fillStyle = '#eef1f6'; g.fillRect(izq, y - 5, L, 10); g.fillStyle = k ? c.rojo : c.acento;
                    var x0 = izq + L * s2(t[0]), x1 = izq + L * s2(t[1]); g.fillRect(x0, y - 5, Math.max(2, x1 - x0), 10);
                    g.fillStyle = c.texto; g.textAlign = 'right'; g.fillText(k ? P.slice(k - 1, k) : '', izq - 8, y); g.textAlign = 'center';
                }
                var arr = 12 + 5 * 17 + 34, q = {izq: izq, der: der, arr: arr, aba: alto - 20, x: [0, Math.max(12, n)], y: [0, 1], nx: 'pasos'}, e = window.mesaDinamica.ejes(g, c, q);
                g.strokeStyle = '#7d8796'; g.lineWidth = 1.3; g.setLineDash([5, 4]); g.beginPath(); g.moveTo(izq, e.y(0.5)); g.lineTo(der, e.y(0.5)); g.stroke(); g.setLineDash([]);
                if (!n) { return; }
                // (cada punto, con el trozo de las letras que le quedan: así no se acumulan los redondeos)
                var o = []; for (k = 0; k < n; k++) { t = trozo(P.slice(k)); o.push(s2((t[0] + t[1]) / 2)); }
                g.strokeStyle = g.fillStyle = c.acento; g.lineWidth = 1.2; g.beginPath(); o.forEach(function (y, k) { g.lineTo(e.x(k), e.y(y)); }); g.stroke();
                o.forEach(function (y, k) { g.fillStyle = y > 0.5 ? c.rojo : c.acento; g.beginPath(); g.arc(e.x(k), e.y(y), 3, 0, 7); g.fill(); if (n < 32 || ancho > 560) { g.fillText(P[k], e.x(k), arr - 11); } });
            },
            info: function () {
                var t = trozo(P), a = s2(t[0]), b = s2(t[1]), d = Math.min(15, Math.max(3, Math.ceil(-Math.log10(Math.abs(b - a))) + 1));
                return P.length ? 'Para dibujar <b>' + P + '</b> hay que empezar en <b>' + num(s2((t[0] + t[1]) / 2), d) + '…</b><br>Arriba, los comienzos que van quedando con cada letra: cada una deja más o menos la mitad.' : 'Escribe letras: <b>I</b>, por debajo de un medio; <b>D</b>, por encima.';
            },
            botones: [['I', function () { if (P.length < 40) { P += 'I'; } }], ['D', function () { if (P.length < 40) { P += 'D'; } }], ['Borrar una', function () { P = P.slice(0, -1); }], ['Borrar todas', function () { P = ''; }],
                ['A cara o cruz', function () { P = ''; for (var k = 0; k < 24; k++) { P += azar() < 0.5 ? 'I' : 'D'; } }]]
        });
        mesa.dibujar();
    });
})();
