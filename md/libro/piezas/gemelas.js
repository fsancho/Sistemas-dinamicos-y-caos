/* La pieza «gemelas»: dos órbitas que empiezan casi en el mismo número (capítulo «Un decimal de menos»).

       :::pieza gemelas

   La segunda empieza copiando solo unas cuantas cifras de la primera. Arriba, las dos; abajo, cuánto se diferencian, en una
   escala en la que cada raya es diez veces más. Se eligen r y cuántas cifras se copian. Sin azar.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('gemelas', function (div) {
        var r = 4, cifras = 3, N = 60, x0 = 0.506127318845;
        function copia() { var k = Math.pow(10, cifras); return Math.floor(x0 * k) / k; }
        function orbita(x) { var o = [x]; for (var k = 0; k < N; k++) { x = r * x * (1 - x); o.push(x); } return o; }
        var mesa = window.mesaDinamica(div, {
            alto: function () { return 360; },
            dibujar: function (g, ancho, alto, c) {
                var a = orbita(x0), b = orbita(copia()), q = {izq: 36, der: ancho - 10, arr: 8, aba: 178, x: [0, N], y: [0, 1], nx: 'pasos'};
                var e = window.mesaDinamica.ejes(g, c, q);
                [[b, c.rojo, 1.4], [a, c.acento, 1.4]].forEach(function (t) {
                    g.strokeStyle = g.fillStyle = t[1]; g.lineWidth = t[2]; g.beginPath(); t[0].forEach(function (y, k) { g.lineTo(e.x(k), e.y(y)); }); g.stroke();
                    t[0].forEach(function (y, k) { g.beginPath(); g.arc(e.x(k), e.y(y), 2.1, 0, 7); g.fill(); });
                });
                var p = {izq: 36, der: ancho - 10, arr: 212, aba: alto - 20, x: [0, N], y: [-16, 0], nx: 'pasos', ny: 'cifras en que coinciden'};
                var s = window.mesaDinamica.ejes(g, c, {izq: p.izq, der: p.der, arr: p.arr, aba: p.aba, x: p.x, y: [-16, 0], nx: 'pasos', ny: 'diferencia (10 elevado a…)'});
                window.mesaDinamica.recorta(g, p);
                g.fillStyle = c.verde; g.strokeStyle = c.verde; g.lineWidth = 1; g.beginPath();
                a.forEach(function (y, k) { g.lineTo(s.x(k), s.y(Math.max(-17, Math.log10(Math.abs(y - b[k]) || 1e-17)))); }); g.stroke();
                a.forEach(function (y, k) { g.beginPath(); g.arc(s.x(k), s.y(Math.max(-17, Math.log10(Math.abs(y - b[k]) || 1e-17))), 2.4, 0, 7); g.fill(); });
                g.restore();
            },
            info: function () {
                var a = orbita(x0), b = orbita(copia()), k = a.findIndex(function (y, i) { return Math.abs(y - b[i]) > 0.1; });
                return '<span style="color:var(--acento)">Azul</span>: empieza en 0,506127318845. <span style="color:#c0392b">Rojo</span>: en <b>' + window.mesaDinamica.numero(copia(), cifras) + '</b>.<br>' +
                    (k < 0 ? 'En ' + N + ' pasos <b>no se separan</b> más de una décima.' : 'A los <b>' + k + '</b> pasos ya se diferencian en más de una décima.');
            },
            deslizadores: [['cifras copiadas', 1, 12, 1, cifras, function (v) { cifras = v; }], ['r', 3, 4, 0.01, r, function (v) { r = v; }]],
            botones: [['r = 3.2', function () { r = 3.2; mesa.poner(1, r); }], ['r = 3.5', function () { r = 3.5; mesa.poner(1, r); }], ['r = 3.9', function () { r = 3.9; mesa.poner(1, r); }], ['r = 4', function () { r = 4; mesa.poner(1, r); }]]
        });
        mesa.dibujar();
    });
})();
