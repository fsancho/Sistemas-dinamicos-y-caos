/* La pieza «flechas»: qué ciclos obliga a tener un ciclo (capítulo «Si hay un ciclo de tres»).

       :::pieza flechas

   Se elige un ciclo de tres, cuatro o cinco números; la regla une sus puntos con rectas. Se elige una longitud y la pieza busca un
   ciclo de esa longitud y lo dibuja. Debajo, qué tramo cae encima de cuál. Sin azar.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('flechas', function (div) {
        var V = [['Ciclo de tres', [2, 3, 1]], ['Ciclo de cuatro', [3, 4, 2, 1]], ['Otro de cuatro', [2, 3, 4, 1]], ['Ciclo de cinco', [3, 5, 4, 2, 1]]], cual = 0, p = 5, num = window.mesaDinamica.numero;
        function f(x) { var v = V[cual][1], k = Math.max(1, Math.min(v.length - 1, Math.floor(x))); return v[k - 1] + (x - k) * (v[k] - v[k - 1]); }
        function cubre(i, j) { var v = V[cual][1]; return Math.min(v[i - 1], v[i]) <= j && Math.max(v[i - 1], v[i]) >= j + 1; }
        function busca() {   // un ciclo de longitud p: se sigue cada camino cerrado de p flechas y se resuelve su ecuación, x = m·x + b
            var v = V[cual][1], n = v.length, hallado = null, propio = null;
            function sigue(c, m, b) {
                if (hallado) { return; }
                var i = c[c.length - 1], s = v[i] - v[i - 1], m2 = s * m, b2 = v[i - 1] - i * s + s * b;
                if (c.length === p) {
                    if (!cubre(i, c[0]) || Math.abs(m2 - 1) < 1e-9) { return; }
                    var x = b2 / (1 - m2), o = [x]; for (var k = 1; k < p; k++) { o.push(f(o[k - 1])); }
                    if (o.every(function (y, k) { return !k || Math.abs(y - x) > 1e-7; })) { if (Math.abs(x - Math.round(x)) < 1e-9) { propio = o; } else { hallado = o; } }
                    return;
                }
                for (var j = 1; j < n; j++) { if (cubre(i, j)) { sigue(c.concat(j), m2, b2); } }
            }
            for (var i = 1; i < n; i++) { sigue([i], 1, 0); }
            return hallado || propio || (p === n ? v.reduce(function (o) { return o.length < n ? o.concat(f(o[o.length - 1])) : o; }, [1]) : null);
        }
        var mesa = window.mesaDinamica(div, {
            alto: function (a) { return a > 520 ? 290 : 450; },
            dibujar: function (g, ancho, alto, c) {
                var v = V[cual][1], n = v.length, L = 250, ancha = ancho > 520, q = {izq: 26, der: 26 + L, arr: 8, aba: 8 + L, x: [0.8, n + 0.2], y: [0.8, n + 0.2], nx: '', ny: ''};
                var e = window.mesaDinamica.ejes(g, c, q), o = busca();
                window.mesaDinamica.recorta(g, q);
                g.strokeStyle = '#9aa1ad'; g.lineWidth = 1; g.beginPath(); g.moveTo(e.x(0.8), e.y(0.8)); g.lineTo(e.x(n + 0.2), e.y(n + 0.2)); g.stroke();
                g.strokeStyle = g.fillStyle = c.acento; g.lineWidth = 2.4; g.beginPath(); v.forEach(function (y, k) { g.lineTo(e.x(k + 1), e.y(y)); }); g.stroke();
                v.forEach(function (y, k) { g.beginPath(); g.arc(e.x(k + 1), e.y(y), 4, 0, 7); g.fill(); });
                if (o) {
                    g.strokeStyle = g.fillStyle = c.rojo; g.lineWidth = 1.4; g.beginPath(); g.moveTo(e.x(o[0]), e.y(o[0]));
                    for (var k = 0; k < p; k++) { var y = o[(k + 1) % p]; g.lineTo(e.x(o[k]), e.y(y)); g.lineTo(e.x(y), e.y(y)); } g.stroke();
                    o.forEach(function (x) { g.beginPath(); g.arc(e.x(x), e.y(x), 3.4, 0, 7); g.fill(); });
                }
                g.restore();
                // los tramos y sus flechas
                var x0 = ancha ? q.der + 40 : 26, x1 = ancho - 14, y0 = ancha ? 70 : q.aba + 50, y1 = y0 + 120, w = (x1 - x0) / (n - 1), T = ['A', 'B', 'C', 'D'];
                g.fillStyle = c.texto; g.fillText('cada tramo, y los tramos que tapa un paso después', (x0 + x1) / 2, y0 - 34);
                for (var i = 1; i < n; i++) {
                    [y0, y1].forEach(function (y) { g.fillStyle = '#eef1f6'; g.strokeStyle = c.acento; g.lineWidth = 1; g.fillRect(x0 + (i - 1) * w + 4, y - 13, w - 8, 26); g.strokeRect(x0 + (i - 1) * w + 4, y - 13, w - 8, 26); g.fillStyle = c.acento; g.fillText(T[i - 1], x0 + (i - 0.5) * w, y); });
                    for (var j = 1; j < n; j++) { if (cubre(i, j)) { g.strokeStyle = '#7d8796'; g.beginPath(); g.moveTo(x0 + (i - 0.5) * w, y0 + 14); g.lineTo(x0 + (j - 0.5) * w, y1 - 16); g.stroke(); g.beginPath(); g.arc(x0 + (j - 0.5) * w, y1 - 15, 2.5, 0, 7); g.fillStyle = '#7d8796'; g.fill(); } }
                }
            },
            info: function () {
                var o = busca(), v = V[cual][1], c = [1], t = [2]; while (c.length < v.length) { c.push(v[c[c.length - 1] - 1]); }
                return 'La regla lleva ' + c.join(' → ') + ' → 1, y entre medias va en línea recta.<br>' + (o ? '<b>Hay</b> un ciclo de longitud <b>' + p + '</b>: ' + o.slice(0, 4).map(function (x) { return num(x, 3); }).join(' → ') + (p > 4 ? ' → …' : '') : '<b>No hay ningún</b> ciclo de longitud <b>' + p + '</b>.');
            },
            deslizadores: [['longitud', 1, 8, 1, p, function (x) { p = x; }]],
            botones: V.map(function (x, i) { return [x[0], function () { cual = i; }]; })
        });
        mesa.dibujar();
    });
})();
