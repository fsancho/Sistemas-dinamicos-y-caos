/* La pieza «gato»: un dibujo que se deshace y vuelve (capítulo «El gato que vuelve»).

       :::pieza gato

   La regla (x, y) → (x + y, x + 2y) sobre los N × N cuadros de un dibujo.  */
(function () {
    'use strict';
    function dibujo(N) {
        var t = document.createElement('canvas'), g; t.width = t.height = N; g = t.getContext('2d', {willReadFrequently: true});
        g.scale(N / 100, N / 100); g.fillStyle = '#f3ead8'; g.fillRect(0, 0, 100, 100);
        g.fillStyle = '#7a5a3a'; g.beginPath(); g.moveTo(20, 45); g.lineTo(22, 10); g.lineTo(45, 28); g.lineTo(55, 28); g.lineTo(78, 10); g.lineTo(80, 45); g.closePath(); g.fill();
        g.beginPath(); g.ellipse(50, 56, 33, 31, 0, 0, 7); g.fill();
        g.fillStyle = '#e9b8a0'; g.beginPath(); g.moveTo(25, 32); g.lineTo(26, 18); g.lineTo(37, 28); g.fill(); g.beginPath(); g.moveTo(75, 32); g.lineTo(74, 18); g.lineTo(63, 28); g.fill();
        g.fillStyle = '#e7d9b8'; g.beginPath(); g.ellipse(50, 70, 16, 12, 0, 0, 7); g.fill();
        g.fillStyle = '#cfe08a'; [37, 63].forEach(function (x) { g.beginPath(); g.ellipse(x, 50, 7, 6, 0, 0, 7); g.fill(); });
        g.fillStyle = '#1d1d1d'; [37, 63].forEach(function (x) { g.beginPath(); g.ellipse(x, 50, 2.2, 5.5, 0, 0, 7); g.fill(); });
        g.fillStyle = '#b5523b'; g.beginPath(); g.moveTo(45, 63); g.lineTo(55, 63); g.lineTo(50, 69); g.fill();
        g.strokeStyle = '#1d1d1d'; g.lineWidth = 1; [[-1], [1]].forEach(function (s) { [66, 71, 76].forEach(function (y, i) { g.beginPath(); g.moveTo(50 + s[0] * 14, y - 1); g.lineTo(50 + s[0] * 44, y - 6 + 5 * i); g.stroke(); }); });
        return new Uint32Array(g.getImageData(0, 0, N, N).data.buffer.slice(0));
    }
    window.libroPiezas.registrar('gato', function (div) {
        var N = 124, orig, im, n;
        function cero() { orig = dibujo(N); im = orig.slice(); n = 0; }
        function paso() { var o = new Uint32Array(N * N); for (var y = 0; y < N; y++) { for (var x = 0; x < N; x++) { o[((x + 2 * y) % N) * N + (x + y) % N] = im[y * N + x]; } } im = o; n++; }
        function igual() { for (var i = 0; i < im.length; i++) { if (im[i] !== orig[i]) { return false; } } return true; }
        cero();
        var mesa = window.mesaDinamica(div, {
            alto: function (ancho) { return Math.min(ancho, 320); },
            dibujar: function (g, ancho, alto) {
                var t = document.createElement('canvas'), L = Math.min(ancho, alto) - 4; t.width = t.height = N;
                t.getContext('2d').putImageData(new ImageData(new Uint8ClampedArray(im.buffer.slice(0)), N, N), 0, 0);
                g.imageSmoothingEnabled = false; g.drawImage(t, (ancho - L) / 2, 2, L, L);
            },
            info: function () { return 'Paso <b>' + n + '</b>, con ' + N + ' × ' + N + ' cuadros.' + (n && igual() ? ' <b>Ha vuelto</b>, cuadro por cuadro.' : ''); },
            mover: function () { if (n && igual()) { n = 0; } paso(); return !igual(); }, ritmo: 260, seguir: 'Hasta que vuelva',
            botones: [['Un paso', paso], ['Desde cero', cero]].concat([124, 100, 101, 144].map(function (k) { return ['N = ' + k, function () { N = k; cero(); }]; }))
        });
        mesa.dibujar();
    });
})();
