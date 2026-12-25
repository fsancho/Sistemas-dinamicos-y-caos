/* La pieza «casi»: elevar al cuadrado una y otra vez (Introducción).

       :::pieza casi

   Dos comienzos casi iguales, uno a cada lado del 1.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('casi', function (div) {
        var n = 0, k = 2;
        function v(s) { return Math.exp(Math.pow(2, n) * Math.log(1 + s * Math.pow(10, -k))); }
        function txt(x) { return x > 1e6 ? 'un número de ' + (Math.floor(Math.pow(2, n) * Math.log10(1 + Math.pow(10, -k))) + 1).toLocaleString('es') + ' cifras' : x < 1e-6 ? (x === 0 ? 'casi cero' : '0,00…') : window.mesaDinamica.numero(x, x < 10 ? Math.max(4, k + 1) : 1); }
        var mesa = window.mesaDinamica(div, {
            alto: function () { return 250; },
            dibujar: function (g, ancho, alto, c) {
                var q = {izq: 34, der: ancho - 12, arr: 10, aba: alto - 28, x: [0, 30], y: [0, 2], nx: 'veces que se ha pulsado'}, e = window.mesaDinamica.ejes(g, c, q); window.mesaDinamica.recorta(g, q);
                g.strokeStyle = c.gris; g.setLineDash([4, 4]); g.beginPath(); g.moveTo(q.izq, e.y(1)); g.lineTo(q.der, e.y(1)); g.stroke(); g.setLineDash([]);
                var fin = n; [[-1, c.acento], [1, c.rojo]].forEach(function (s) { g.strokeStyle = g.fillStyle = s[1]; g.lineWidth = 1.5; g.beginPath(); for (n = 0; n <= fin; n++) { g.lineTo(e.x(n), e.y(Math.min(9, v(s[0])))); } g.stroke(); for (n = 0; n <= fin; n++) { g.beginPath(); g.arc(e.x(n), e.y(Math.min(9, v(s[0]))), 4, 0, 7); g.fill(); } }); n = fin; g.restore();
            },
            info: function () { return (n ? 'Tras ' + n + (n === 1 ? ' cuadrado' : ' cuadrados') : 'Al empezar') + ': en azul, <b>' + txt(v(-1)) + '</b>; en rojo, <b>' + txt(v(1)) + '</b>.'; },
            deslizadores: [['decimales iguales', 1, 8, 1, 2, function (x) { k = x; n = 0; }]],
            mover: function () { n++; return n < 30 && v(1) < 1e12; }, ritmo: 350, seguir: 'Seguir solo',
            botones: [['Elevar al cuadrado', function () { n = Math.min(30, n + 1); }], ['Desde cero', function () { n = 0; }]]
        });
        mesa.dibujar();
    });
})();
