/* La pieza «presas»: conejos y zorros (capítulo «Zorros y conejos»).

       :::pieza presas

   A la izquierda, el plano (conejos, zorros) con la vuelta que se da; a la derecha, las dos poblaciones en el tiempo.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('presas', function (div) {
        var ini = [60, 20], caza = 0, sitio = 0, camino, k = 0, cierre = 2000, e, num = window.mesaDinamica.numero, H = 0.02;
        function f(p) { return [p[0] * (1 - caza - sitio * p[0] / 400 - p[1] / 20), p[1] * (-0.5 - caza + p[0] / 200)]; }
        function paso(p) { var m = function (q, v, h) { return [q[0] + h * v[0], q[1] + h * v[1]]; }, a = f(p), b = f(m(p, a, H / 2)), c = f(m(p, b, H / 2)), d = f(m(p, c, H)); return [0, 1].map(function (i) { return p[i] + H * (a[i] + 2 * b[i] + 2 * c[i] + d[i]) / 6; }); }
        function traza() { var p = ini, i; camino = [p]; for (i = 0; i < 2000; i++) { p = paso(p); camino.push(p); } k = 0; vueltas(); }
        function vueltas() {   // sin límite de sitio, el punto vuelve a empezar tras un número entero de vueltas: no se ve ningún salto
            var o = eq(), giro = 0, una = 0, ang = function (p) { return Math.atan2((p[1] - o[1]) / o[1], (p[0] - o[0]) / o[0]); }, a = ang(camino[0]), i, b;
            cierre = 2000; if (sitio) { return; }
            for (i = 1; i <= 2000 && !una; i++) { b = ang(camino[i]); giro += Math.atan2(Math.sin(b - a), Math.cos(b - a)); a = b; if (Math.abs(giro) >= 2 * Math.PI) { una = i; } }
            if (una) { cierre = una * Math.floor(2000 / una); }
        }
        function eq() { var x = 100 * (1 + 2 * caza); return [x, 20 * (1 - caza - sitio * x / 400)]; }
        traza();
        var mesa = window.mesaDinamica(div, {
            alto: function (ancho) { return ancho < 520 ? 520 : 290; },
            dibujar: function (g, ancho, alto, c) {
                var M = window.mesaDinamica, est = ancho < 520, W = est ? ancho : ancho * 0.45;
                var q = {izq: 34, der: W - 10, arr: 8, aba: est ? 250 : alto - 30, x: [0, 320], y: [0, 70], nx: 'conejos', ny: 'zorros'};
                e = M.ejes(g, c, q); M.recorta(g, q);
                g.strokeStyle = c.acento; g.lineWidth = 1.6; g.beginPath(); camino.forEach(function (p) { g.lineTo(e.x(p[0]), e.y(p[1])); }); g.stroke();
                var o = eq(); g.strokeStyle = c.texto; g.beginPath(); g.moveTo(e.x(o[0]) - 5, e.y(o[1])); g.lineTo(e.x(o[0]) + 5, e.y(o[1])); g.moveTo(e.x(o[0]), e.y(o[1]) - 5); g.lineTo(e.x(o[0]), e.y(o[1]) + 5); g.stroke();
                g.fillStyle = c.rojo; g.beginPath(); g.arc(e.x(camino[k][0]), e.y(camino[k][1]), 5, 0, 7); g.fill(); g.restore();
                var s = {izq: est ? 34 : W + 34, der: ancho - 10, arr: est ? 290 : 8, aba: alto - 30, x: [0, 40], y: [0, 320], nx: 'años'}, u = M.ejes(g, c, s);
                M.recorta(g, s);
                [[0, c.acento, 1], [1, c.rojo, 4]].forEach(function (d) { g.strokeStyle = d[1]; g.lineWidth = 1.6; g.beginPath(); camino.forEach(function (p, i) { g.lineTo(u.x(i * H), u.y(p[d[0]] * d[2])); }); g.stroke(); });
                g.strokeStyle = c.gris; g.beginPath(); g.moveTo(u.x(k * H), s.arr); g.lineTo(u.x(k * H), s.aba); g.stroke(); g.restore();
            },
            info: function () { var p = camino[k], o = eq(); return 'Ahora, <b>' + Math.round(p[0]) + '</b> conejos y <b>' + Math.round(p[1]) + '</b> zorros. El equilibrio (la cruz): ' + num(o[0], 0) + ' y ' + num(o[1], 0) + '.<br>A la derecha, en azul los conejos; en rojo los zorros, a cuatro veces su tamaño.'; },
            pulsar: function (x, y) { var a = e.ax(x), b = e.ay(y); if (a > 3 && a < 320 && b > 1 && b < 70) { ini = [a, b]; traza(); } },
            mover: function () { k = (k + 6) % cierre; return true; }, ritmo: 40, seguir: 'En marcha',
            deslizadores: [['caza (de los dos)', 0, 0.25, 0.05, 0, function (v) { caza = v; traza(); }]],
            botones: [['Sitio sin límite', function () { sitio = 0; traza(); }], ['Sitio para 400 conejos', function () { sitio = 1; traza(); }]]
        });
        mesa.dibujar();
    });
})();
