/* La pieza «pesca»: una población que crece y a la que se le quita cada año una cuota (capítulo «Pescar un poco más»).

       :::pieza pesca

   A la izquierda, lo que nace cada año según los peces que hay, y la cuota: donde se cruzan, la población se queda igual. A la
   derecha, lo que pasa en sesenta años. Se mueven la cuota y la población de partida (también pulsando). Sin azar.  */
(function () {
    'use strict';
    window.libroPiezas.registrar('pesca', function (div) {
        var r = 0.5, K = 1000, h = 110, x0 = 900, N = 60, eI, eD, qI, qD;
        function nace(x) { return r * x * (1 - x / K); }
        function historia(x) { var o = [x]; for (var k = 0; k < N; k++) { x = Math.max(0, x + nace(x) - h); if (o[k] === 0) { x = 0; } o.push(x); } return o; }
        function fijos() { var d = 1 - 4 * h / (r * K); return d < 0 ? null : [K / 2 * (1 - Math.sqrt(d)), K / 2 * (1 + Math.sqrt(d))]; }
        var mesa = window.mesaDinamica(div, {
            alto: function (a) { return a > 560 ? 250 : 440; },
            dibujar: function (g, ancho, alto, c) {
                var ancha = ancho > 560, m = ancha ? Math.round(ancho * 0.42) : ancho - 8, p = fijos(), o = historia(x0);
                qI = {izq: 40, der: m, arr: 10, aba: ancha ? alto - 22 : 190, x: [0, K], y: [0, 160], nx: 'peces que hay', ny: 'al año'};
                qD = {izq: ancha ? m + 50 : 40, der: ancho - 8, arr: ancha ? 10 : 226, aba: alto - 22, x: [0, N], y: [0, K], nx: 'años', ny: 'peces'};
                eI = window.mesaDinamica.ejes(g, c, qI); eD = window.mesaDinamica.ejes(g, c, qD);
                g.strokeStyle = c.acento; g.lineWidth = 2.4; g.beginPath(); for (var i = 0; i <= 100; i++) { g.lineTo(eI.x(K * i / 100), eI.y(nace(K * i / 100))); } g.stroke();
                g.strokeStyle = c.rojo; g.lineWidth = 2; g.beginPath(); g.moveTo(qI.izq, eI.y(h)); g.lineTo(qI.der, eI.y(h)); g.stroke();
                g.textAlign = 'left'; g.fillStyle = c.acento; g.fillText('nacen', eI.x(870), eI.y(nace(870)) - 6); g.fillStyle = c.rojo; g.fillText('se pescan', eI.x(20), eI.y(h) - 9); g.textAlign = 'center';
                if (p) { p.forEach(function (x, k) {
                    g.beginPath(); g.arc(eI.x(x), eI.y(h), 5.5, 0, 7); g.fillStyle = k ? c.verde : '#fff'; g.fill(); g.strokeStyle = k ? c.verde : c.rojo; g.lineWidth = 2; g.stroke();
                    g.setLineDash([5, 4]); g.lineWidth = 1.3; g.beginPath(); g.moveTo(qD.izq, eD.y(x)); g.lineTo(qD.der, eD.y(x)); g.stroke(); g.setLineDash([]); }); }
                [150, 300, 450, 600, 750, 1000].forEach(function (x) { g.strokeStyle = '#c3cad6'; g.lineWidth = 1.2; g.beginPath(); historia(x).forEach(function (y, k) { g.lineTo(eD.x(k), eD.y(y)); }); g.stroke(); });
                g.strokeStyle = c.acento; g.lineWidth = 2.6; g.beginPath(); o.forEach(function (y, k) { g.lineTo(eD.x(k), eD.y(y)); }); g.stroke();
                g.fillStyle = c.acento; g.beginPath(); g.arc(eD.x(0), eD.y(x0), 5, 0, 7); g.fill();
            },
            info: function () {
                var o = historia(x0), fin = o.indexOf(0), p = fijos(), s = 'Cuota: <b>' + h + '</b> mil toneladas al año, empezando con ' + Math.round(x0) + '. ';
                if (fin >= 0) { s += '<b>A los ' + fin + ' años no queda ninguno.</b>'; } else { s += 'A los ' + N + ' años hay <b>' + Math.round(o[N]) + '</b>.'; }
                return s + (h === 0 ? '<br>Sin pesca no hay punto sin retorno: por pocos que queden, se recuperan.' : p ? '<br>La línea roja es el punto sin retorno: por debajo de ' + Math.round(p[0]) + ', la población desaparece.' : '<br>La cuota pasa por encima de la curva: se pesca más de lo que puede nacer, haya los peces que haya.');
            },
            arrastrar: true,
            pulsar: function (x, y) {
                var v = x >= qD.izq - 5 && y >= qD.arr - 5 ? eD.ay(y) : eI.ax(x);
                x0 = Math.round(Math.max(1, Math.min(K, v)));
            },
            deslizadores: [['cuota', 0, 150, 1, h, function (v) { h = v; }]],
            botones: [['Cuota 120', function () { h = 120; mesa.poner(0, h); }], ['Cuota 128', function () { h = 128; mesa.poner(0, h); }], ['Empezar con 900', function () { x0 = 900; }], ['Empezar con 300', function () { x0 = 300; }]]
        });
        mesa.dibujar();
    });
})();
