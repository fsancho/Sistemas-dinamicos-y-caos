/* La pieza «latido»: el oscilador de van der Pol (capítulo «Un latido que se sostiene»).

       :::pieza latido

   A la izquierda, el plano (x, velocidad); a la derecha, x en el tiempo. Pulsando en el plano se le da un golpe.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('latido', function (div) {
        var mu = 1, p = [0.1, 0], cola = [p], e, H = 0.01, num = window.mesaDinamica.numero;
        function f(q) { return [q[1], mu * (1 - q[0] * q[0]) * q[1] - q[0]]; }
        function paso(q) { var m = function (v, h) { return [q[0] + h * v[0], q[1] + h * v[1]]; }, a = f(q), b = f(m(a, H / 2)), c = f(m(b, H / 2)), d = f(m(c, H)); return [0, 1].map(function (i) { return Math.max(-20, Math.min(20, q[i] + H * (a[i] + 2 * b[i] + 2 * c[i] + d[i]) / 6)); }); }
        function anda(k) { for (var i = 0; i < k; i++) { p = paso(p); cola.push(p); } if (cola.length > 4000) { cola = cola.slice(-4000); } }
        anda(3000);
        var mesa = window.mesaDinamica(div, {
            alto: function (ancho) { return ancho < 520 ? 500 : 280; },
            dibujar: function (g, ancho, alto, c) {
                var M = window.mesaDinamica, est = ancho < 520, W = est ? ancho : ancho * 0.42, Y = Math.max(4, 1.6 * mu + 2);
                var q = {izq: 30, der: W - 10, arr: 8, aba: est ? 250 : alto - 30, x: [-4, 4], y: [-Y, Y], nx: 'x', ny: 'velocidad'};
                e = M.ejes(g, c, q); M.recorta(g, q); g.strokeStyle = c.acento; g.lineWidth = 1.4; g.beginPath(); cola.forEach(function (s) { g.lineTo(e.x(s[0]), e.y(s[1])); }); g.stroke();
                g.fillStyle = c.rojo; g.beginPath(); g.arc(e.x(p[0]), e.y(p[1]), 5, 0, 7); g.fill(); g.restore();
                var s = {izq: est ? 30 : W + 30, der: ancho - 10, arr: est ? 290 : 8, aba: alto - 30, x: [-40, 0], y: [-4, 4], nx: 'tiempo'}, u = M.ejes(g, c, s);
                M.recorta(g, s); g.strokeStyle = c.acento; g.lineWidth = 1.6; g.beginPath(); cola.forEach(function (r, i) { g.lineTo(u.x((i - cola.length + 1) * H), u.y(r[0])); }); g.stroke(); g.restore();
            },
            info: function () { var a = 0; cola.slice(-1200).forEach(function (r) { a = Math.max(a, Math.abs(r[0])); }); return 'μ = <b>' + num(mu, 1) + '</b>. En los últimos doce segundos, x ha llegado hasta <b>' + num(a, 2) + '</b>.'; },
            pulsar: function (x, y) { p = [Math.max(-4, Math.min(4, e.ax(x))), e.ay(y)]; if (Math.abs(p[1]) < 12) { cola.push(p); anda(1); } },
            mover: function () { anda(10); return true; }, ritmo: 40, seguir: 'En marcha',
            deslizadores: [['μ', -0.5, 6, 0.1, 1, function (v) { mu = v; }]],
            botones: [['Casi parado', function () { p = [0.05, 0]; cola = [p]; anda(1); }], ['Un golpe', function () { p = [3.8, 0]; cola.push(p); anda(1); }]]
        });
        mesa.dibujar();
    });
})();
