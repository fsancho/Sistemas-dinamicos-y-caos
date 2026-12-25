/* La pieza «telarana»: repetir una regla y dibujar lo que pasa, en escalera (capítulo «La tecla del coseno»).

       :::pieza telarana

   Se elige la regla y, pulsando en la figura, el número con el que se empieza. A la izquierda, la escalera entre la curva y la
   diagonal; a la derecha (debajo, en una pantalla estrecha), los números uno tras otro. Sin azar.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('telarana', function (div) {
        var R = [['cos x', Math.cos, [0, 1.4], 0.1], ['√x', Math.sqrt, [0, 4], 0.05], ['x²', function (x) { return x * x; }, [0, 1.4], 0.95],
            ['1 + 1/x', function (x) { return 1 + 1 / x; }, [0.4, 3.6], 0.5], ['x²  −  1', function (x) { return x * x - 1; }, [-1.4, 1.9], 0.5], ['3.9·x·(1 − x)', function (x) { return 3.9 * x * (1 - x); }, [0, 1], 0.2]];
        var cual = 0, x0 = R[0][3], n = 14, e, num = window.mesaDinamica.numero;
        function orbita() { var o = [x0]; for (var k = 0; k < n; k++) { o.push(R[cual][1](o[k])); } return o; }
        var mesa = window.mesaDinamica(div, {
            alto: function (a) { return a > 560 ? 300 : 460; },
            dibujar: function (g, ancho, alto, c) {
                var f = R[cual][1], v = R[cual][2], ancha = ancho > 560, L = ancha ? 270 : Math.min(ancho - 50, 270), o = orbita();
                var q = {izq: 34, der: 34 + L, arr: 8, aba: 8 + L, x: v, y: v, nx: 'ahora', ny: 'después'};
                e = window.mesaDinamica.ejes(g, c, q);
                window.mesaDinamica.recorta(g, q);
                g.strokeStyle = '#9aa1ad'; g.lineWidth = 1.2; g.beginPath(); g.moveTo(e.x(v[0]), e.y(v[0])); g.lineTo(e.x(v[1]), e.y(v[1])); g.stroke();
                g.strokeStyle = c.acento; g.lineWidth = 2.4; g.beginPath();
                for (var i = 0; i <= 200; i++) { var x = v[0] + (v[1] - v[0]) * i / 200; g.lineTo(e.x(x), e.y(f(x))); } g.stroke();
                g.strokeStyle = c.rojo; g.lineWidth = 1.3; g.beginPath(); g.moveTo(e.x(x0), e.y(v[0]));
                o.slice(0, -1).forEach(function (x, k) { if (Math.abs(o[k + 1]) < 1e6) { g.lineTo(e.x(x), e.y(o[k + 1])); g.lineTo(e.x(o[k + 1]), e.y(o[k + 1])); } }); g.stroke();
                g.restore();
                g.fillStyle = c.rojo; g.beginPath(); g.arc(e.x(x0), q.aba, 5, 0, 7); g.fill();
                var p = ancha ? {izq: q.der + 48, der: ancho - 8, arr: 8, aba: q.aba, x: [0, n], y: v, nx: 'pasos'} : {izq: 34, der: ancho - 10, arr: q.aba + 28, aba: alto - 20, x: [0, n], y: v, nx: 'pasos'};
                var s = window.mesaDinamica.ejes(g, c, p); window.mesaDinamica.recorta(g, p);
                g.strokeStyle = c.rojo; g.lineWidth = 1.2; g.beginPath(); o.forEach(function (y, k) { if (Math.abs(y) < 1e6) { g.lineTo(s.x(k), s.y(y)); } }); g.stroke();
                g.fillStyle = c.rojo; o.forEach(function (y, k) { g.beginPath(); g.arc(s.x(k), s.y(y), 2.6, 0, 7); g.fill(); }); g.restore();
            },
            info: function () {
                var o = orbita(), u = o[n];
                return 'La regla: <b>' + R[cual][0] + '</b>. Empiezas en <b>' + num(x0, 2) + '</b> y, tras ' + n + ' pasos, estás en <b>' + (Math.abs(u) > 1e6 ? 'un número enorme' : num(u, 5)) + '</b>.';
            },
            arrastrar: true,
            pulsar: function (x) { var v = R[cual][2]; x0 = Math.round(100 * Math.max(v[0], Math.min(v[1], e.ax(x)))) / 100; if (cual === 3) { x0 = Math.max(0.4, x0); } },
            botones: [['Un paso más', function () { n = Math.min(60, n + 1); }], ['Un paso menos', function () { n = Math.max(1, n - 1); }]]
                .concat(R.map(function (r, i) { return [r[0], function () { cual = i; x0 = r[3]; n = 14; }]; }))
        });
        mesa.dibujar();
    });
})();
