/* La pieza «logistica»: una población que se repite, salta o no se para, según lo deprisa que crece (capítulo «Una
   población que salta»).

       :::pieza logistica

   Arriba, para cada r, los valores en los que acaba la población (el diagrama de bifurcación); se pulsa en él para elegir r.
   Abajo, los últimos años con esa r. «Ampliar» se acerca a lo elegido. Sin azar.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('logistica', function (div) {
        var r = 3.2, v = [2.6, 4], w = [0, 1], N = 40, e, foto = null, clave = '';
        function tras(r0, n) { var x = 0.37; for (var k = 0; k < n; k++) { x = r0 * x * (1 - x); } return x; }
        function periodo() { var x = tras(r, 20000), y = x; for (var p = 1; p <= 64; p++) { y = r * y * (1 - y); if (Math.abs(y - x) < 1e-6) { return p; } } return 0; }
        function diagrama(L, A, color) {
            var k = [L, A, v, w].join(); if (k === clave) { return; } clave = k;
            foto = document.createElement('canvas'); foto.width = 2 * L; foto.height = 2 * A;
            var g = foto.getContext('2d'); g.fillStyle = color; g.globalAlpha = 0.32;
            for (var i = 0; i < 2 * L; i++) {
                var q = v[0] + (v[1] - v[0]) * (i + 0.5) / (2 * L), x = tras(q, 500);
                for (var j = 0; j < 220; j++) { x = q * x * (1 - x); var y = (1 - (x - w[0]) / (w[1] - w[0])) * 2 * A; if (y >= 0 && y < 2 * A) { g.fillRect(i, y, 1, 1.3); } }
            }
        }
        var mesa = window.mesaDinamica(div, {
            alto: function (a) { return a > 560 ? 380 : 360; },
            dibujar: function (g, ancho, alto, c) {
                var A = alto - 170, q = {izq: 36, der: ancho - 10, arr: 8, aba: 8 + A, x: v, y: w, nx: 'r', ny: 'valores al final'};
                e = window.mesaDinamica.ejes(g, c, q); diagrama(q.der - q.izq, A, c.acento);
                g.drawImage(foto, q.izq, q.arr, q.der - q.izq, A);
                g.strokeStyle = c.rojo; g.lineWidth = 1.4; g.beginPath(); g.moveTo(e.x(r), q.arr); g.lineTo(e.x(r), q.aba); g.stroke();
                var p = {izq: 36, der: ancho - 10, arr: q.aba + 32, aba: alto - 20, x: [0, N], y: [0, 1], nx: 'años'}, s = window.mesaDinamica.ejes(g, c, p), x = tras(r, 2000);
                g.strokeStyle = c.rojo; g.fillStyle = c.rojo; g.lineWidth = 1.2; g.beginPath(); var pts = [];
                for (var k = 0; k <= N; k++) { pts.push([s.x(k), s.y(x)]); x = r * x * (1 - x); }
                pts.forEach(function (t) { g.lineTo(t[0], t[1]); }); g.stroke(); pts.forEach(function (t) { g.beginPath(); g.arc(t[0], t[1], 2.4, 0, 7); g.fill(); });
            },
            info: function () {
                var p = periodo(); return 'Con <b>r = ' + window.mesaDinamica.numero(r, 3) + '</b>, la población ' + (p === 1 ? 'se queda <b>quieta</b>.' : p ? 'acaba repitiendo <b>' + p + '</b> valores.' : '<b>no se repite</b>, al menos en 64 años.');
            },
            arrastrar: true,
            pulsar: function (x, y) { if (y < e.y(w[0]) + 5) { r = Math.max(v[0], Math.min(v[1], e.ax(x))); mesa.poner(0, r); } },
            deslizadores: [['r', 2.6, 4, 0.001, r, function (x) { r = x; if (r < v[0] || r > v[1]) { v = [2.6, 4]; w = [0, 1]; } }]],
            botones: [2.8, 3.2, 3.5, 3.83, 3.9].map(function (x) { return [window.mesaDinamica.numero(x, x === 3.83 ? 2 : 1), function () { r = x; v = [2.6, 4]; w = [0, 1]; mesa.poner(0, r); }]; })
                .concat([['Ampliar', function () {
                    var a = (v[1] - v[0]) / 3.2, m = (w[1] - w[0]) / 2.2, x = tras(r, 3000), b = x;
                    if (a < 1e-5) { return; }
                    for (var k = 0; k < 64; k++) { x = r * x * (1 - x); if (Math.abs(x - 0.5) < Math.abs(b - 0.5)) { b = x; } }
                    v = [Math.max(2.6, Math.min(4 - a, r - a / 2)), 0]; v[1] = v[0] + a; w = [Math.max(0, b - m / 2), 0]; w[1] = w[0] + m;
                }], ['Verlo entero', function () { v = [2.6, 4]; w = [0, 1]; }]])
        });
        mesa.dibujar();
    });
})();
