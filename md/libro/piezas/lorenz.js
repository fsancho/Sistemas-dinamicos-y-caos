/* La pieza «lorenz»: dos tiempos que empiezan casi iguales (capítulo «El tiempo que hará»).

       :::pieza lorenz

   Las ecuaciones de Lorenz desde dos comienzos que se diferencian en una cifra decimal.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('lorenz', function (div) {
        var ro = 28, dec = 3, H = 0.01, a, b, ca, cb, t, sep, num = window.mesaDinamica.numero;
        function f(p) { return [10 * (p[1] - p[0]), p[0] * (ro - p[2]) - p[1], p[0] * p[1] - 8 / 3 * p[2]]; }
        function paso(p) { var m = function (v, h) { return p.map(function (x, i) { return x + h * v[i]; }); }, k = f(p), l = f(m(k, H / 2)), n = f(m(l, H / 2)), o = f(m(n, H)); return p.map(function (x, i) { return x + H * (k[i] + 2 * l[i] + 2 * n[i] + o[i]) / 6; }); }
        function cero() { a = [1, 1, 20]; for (var i = 0; i < 1500; i++) { a = paso(a); } b = [a[0] + Math.pow(10, -dec), a[1], a[2]]; ca = [a]; cb = [b]; t = 0; sep = null; }
        function anda(k) { for (var i = 0; i < k; i++) { a = paso(a); b = paso(b); ca.push(a); cb.push(b); t += H; if (sep === null && Math.abs(a[0] - b[0]) > 5) { sep = t; } } }
        cero(); anda(300);
        var mesa = window.mesaDinamica(div, {
            alto: function (ancho) { return ancho < 520 ? 480 : 420; },
            dibujar: function (g, ancho, alto, c) {
                var M = window.mesaDinamica, q = {izq: 30, der: ancho - 10, arr: 8, aba: alto - 190, x: [-28, 28], y: [0, ro > 40 ? 160 : 52], nx: 'x', ny: 'z'}, e;
                if (ro > 40) { q.x = [-60, 60]; }
                e = M.ejes(g, c, q); M.recorta(g, q);
                [[ca, c.acento, a], [cb, c.rojo, b]].forEach(function (s) { g.strokeStyle = s[1]; g.lineWidth = 1; g.globalAlpha = 0.75; g.beginPath(); s[0].slice(-2500).forEach(function (p) { g.lineTo(e.x(p[0]), e.y(p[2])); }); g.stroke(); g.globalAlpha = 1; g.fillStyle = s[1]; g.beginPath(); g.arc(e.x(s[2][0]), e.y(s[2][2]), 5, 0, 7); g.fill(); }); g.restore();
                var T = Math.max(20, t), s = {izq: 30, der: ancho - 10, arr: alto - 150, aba: alto - 28, x: [T - 20, T], y: q.x, nx: 'tiempo', ny: 'x'}, u = M.ejes(g, c, s); M.recorta(g, s);
                [[ca, c.acento], [cb, c.rojo]].forEach(function (k) { g.strokeStyle = k[1]; g.lineWidth = 1.4; g.beginPath(); var i0 = Math.max(0, k[0].length - 2001); for (var i = i0; i < k[0].length; i += 2) { g.lineTo(u.x(i * H), u.y(k[0][i][0])); } g.stroke(); }); g.restore();
            },
            info: function () { return 'Tiempo ' + num(t, 1) + '. Los dos empezaron a una distancia de 10<sup>−' + dec + '</sup>; ahora están a <b>' + Math.hypot(a[0] - b[0], a[1] - b[1], a[2] - b[2]).toPrecision(2).replace('.', ',') + '</b>.' + (sep ? ' Se separaron en el tiempo <b>' + num(sep, 1) + '</b>.' : ''); },
            mover: function () { anda(4); return t < 300; }, ritmo: 40, seguir: 'En marcha',
            deslizadores: [['decimal que cambia', 1, 12, 1, 3, function (v) { dec = v; cero(); }]],
            botones: [['Desde cero', cero], ['ρ = 28', function () { ro = 28; cero(); }], ['ρ = 14', function () { ro = 14; cero(); }], ['ρ = 100.5', function () { ro = 100.5; cero(); }]]
        });
        mesa.dibujar();
    });
})();
