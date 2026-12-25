/* La pieza «relojes»: muchos relojes que se escuchan (capítulo «Relojes que se ponen de acuerdo»).

       :::pieza relojes

   El modelo de Kuramoto: cada punto gira a su ritmo y tira hacia la media de los demás.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('relojes', function (div) {
        var N = 80, K = 0, w, th, r, psi, hist, H = 0.05, num = window.mesaDinamica.numero, al = window.mesaDinamica.fijo(7);
        w = []; for (var i = 0; i < N; i++) { w.push(0.5 * Math.tan(Math.PI * ((i + 0.5) / N - 0.5))); }
        function mide() { var c = 0, s = 0; th.forEach(function (t) { c += Math.cos(t); s += Math.sin(t); }); r = Math.hypot(c, s) / N; psi = Math.atan2(s, c); }
        function cero() { th = w.map(function () { return 2 * Math.PI * al(); }); hist = []; mide(); }
        function anda(k) { for (var j = 0; j < k; j++) { mide(); for (var i = 0; i < N; i++) { var v = w[i] + K * r * Math.sin(psi - th[i]), m = th[i] + H / 2 * v; th[i] += H * (w[i] + K * r * Math.sin(psi - m)); } hist.push(r); if (hist.length > 1600) { hist.shift(); } } mide(); }
        cero(); anda(400);
        var mesa = window.mesaDinamica(div, {
            alto: function (ancho) { return ancho < 520 ? 470 : 280; },
            dibujar: function (g, ancho, alto, c) {
                var M = window.mesaDinamica, est = ancho < 520, R = est ? Math.min(120, ancho / 2 - 20) : alto / 2 - 18, X = est ? ancho / 2 : R + 16, Y = est ? R + 12 : alto / 2;
                g.strokeStyle = c.gris; g.lineWidth = 1; g.beginPath(); g.arc(X, Y, R, 0, 7); g.stroke();
                th.forEach(function (t, i) { var v = w[i] + K * r * Math.sin(psi - t), junto = Math.abs(w[i]) <= K * r; g.fillStyle = junto ? c.acento : c.rojo; g.globalAlpha = 0.75; g.beginPath(); g.arc(X + R * Math.cos(t), Y - R * Math.sin(t), 4, 0, 7); g.fill(); }); g.globalAlpha = 1;
                g.strokeStyle = c.texto; g.lineWidth = 3; g.beginPath(); g.moveTo(X, Y); g.lineTo(X + R * r * Math.cos(psi), Y - R * r * Math.sin(psi)); g.stroke();
                var s = {izq: est ? 34 : 2 * R + 70, der: ancho - 10, arr: est ? 2 * R + 40 : 8, aba: alto - 30, x: [-80, 0], y: [0, 1], nx: 'tiempo', ny: 'acuerdo'}, u = M.ejes(g, c, s); M.recorta(g, s);
                if (K > 1) { g.strokeStyle = c.rojo; g.setLineDash([5, 4]); g.lineWidth = 1.3; g.beginPath(); g.moveTo(s.izq, u.y(Math.sqrt(1 - 1 / K))); g.lineTo(s.der, u.y(Math.sqrt(1 - 1 / K))); g.stroke(); g.setLineDash([]); }
                g.strokeStyle = c.acento; g.lineWidth = 1.7; g.beginPath(); hist.forEach(function (q, i) { g.lineTo(u.x((i - hist.length + 1) * H), u.y(q)); }); g.stroke(); g.restore();
            },
            info: function () { return 'K = <b>' + num(K, 2) + '</b>. Acuerdo: <b>' + num(r, 2) + '</b> (la flecha). En azul, los que el tirón de ahora mismo puede sujetar; en rojo, los que siguen a su aire.' + (K > 1 ? '<br>La línea de rayas es lo que predice la teoría para muchísimos relojes.' : ''); },
            mover: function () { anda(3); return true; }, ritmo: 40, seguir: 'En marcha',
            deslizadores: [['cuánto se escuchan, K', 0, 3, 0.05, 0, function (v) { K = v; }]],
            botones: [['Desordenar', function () { cero(); anda(1); }]]
        });
        mesa.dibujar();
    });
})();
