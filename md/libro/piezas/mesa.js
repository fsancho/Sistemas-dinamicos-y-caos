/* La MESA común de las piezas de este códice: el lienzo que se adapta al ancho, la línea de datos, los deslizadores, los
   botones y el movimiento. No es una pieza: la usan las demás (va la primera en [web] scripts de libro.toml).

       var mesa = window.mesaDinamica(div, {
           alto: function (ancho) { return 200; },            // el alto del lienzo, según el ancho
           dibujar: function (g, ancho, alto, tinta) { … },   // en píxeles; tinta: acento, rojo, verde, gris, texto
           info: function () { return 'HTML'; },              // lo que dice debajo
           deslizadores: [['nombre', mín, máx, paso, inicio, function (v) { … }, formato]],   // (opcional) con el valor nuevo
           botones: [['Texto', function (boton) { … }], …],   // tras cada uno se vuelve a dibujar
           pulsar: function (x, y) { … },                     // (opcional) al pulsar en el lienzo, en píxeles
           arrastrar: true,                                   // … y también al arrastrar
           mover: function () { … return false para parar },  // (opcional) un paso del movimiento: pone un botón «Seguir»
           ritmo: 60                                          // milisegundos entre dos pasos
       });
       mesa.dibujar(); mesa.poner(i, v); mesa.parar();        // volver a dibujar; cambiar un deslizador; pararla
       var e = mesaDinamica.ejes(g, tinta, {izq: 40, der: 380, arr: 10, aba: 180, x: [0, 1], y: [0, 4], nx: 'x', ny: 'y'});
       e.x(0.5), e.y(2)                                       // de la gráfica a píxeles; e.ax(px), e.ay(py), al revés
       mesaDinamica.numero(0.12345, 3)                        // '0,123'
       mesaDinamica.fijo(7)                                   // un azar que siempre da lo mismo (para empezar)  */
(function () {
    'use strict';
    function numero(v, d) { return Number(v).toLocaleString('es', {minimumFractionDigits: d, maximumFractionDigits: d, useGrouping: Math.abs(v) >= 10000}); }
    function marcas(a, b, n) {
        var bruto = (b - a) / n, p = Math.pow(10, Math.floor(Math.log10(bruto))), r = bruto / p, paso = (r < 1.5 ? 1 : r < 3.5 ? 2 : r < 7.5 ? 5 : 10) * p, s = [];
        for (var v = Math.ceil(a / paso - 1e-9) * paso; v <= b + paso * 1e-6; v += paso) { s.push(Math.abs(v) < paso * 1e-6 ? 0 : v); }
        return {v: s, d: Math.max(0, -Math.floor(Math.log10(paso) + 1e-9))};
    }
    window.mesaDinamica = function (div, o) {
        var caja = document.createElement('div'), lienzo = document.createElement('canvas');
        caja.className = 'pieza-grafica';
        lienzo.style.cursor = 'default';
        lienzo.setAttribute('role', 'img');
        caja.append(lienzo);
        var info = document.createElement('div'), mandos = document.createElement('div'), fila = document.createElement('div'), D = [];
        info.className = 'pieza-leyenda pieza-grafo-info';
        mandos.className = fila.className = 'pieza-controles';
        div.append(caja, info);
        if (o.deslizadores) { div.append(mandos); }
        div.append(fila);
        function ancho_() { return Math.max(260, Math.round(caja.clientWidth || 600)); }
        function dibujar() {
            var ancho = ancho_(), alto = Math.round(o.alto(ancho));
            var dpr = Math.max(2, window.devicePixelRatio || 1);
            if (lienzo.width !== ancho * dpr || lienzo.height !== alto * dpr) { lienzo.width = ancho * dpr; lienzo.height = alto * dpr; lienzo.style.aspectRatio = ancho + ' / ' + alto; }
            var g = lienzo.getContext('2d');
            g.setTransform(dpr, 0, 0, dpr, 0, 0);
            g.clearRect(0, 0, ancho, alto);
            g.font = '11px system-ui, sans-serif'; g.textAlign = 'center'; g.textBaseline = 'middle'; g.lineJoin = 'round';
            o.dibujar(g, ancho, alto, {
                acento: getComputedStyle(div).getPropertyValue('--acento').trim() || '#1d3a5f',
                rojo: '#c0392b', verde: '#2e7d4f', gris: '#d5d8dd', texto: '#555'
            });
            info.innerHTML = o.info();
            lienzo.setAttribute('aria-label', info.textContent);
        }
        (o.deslizadores || []).forEach(function (x, i) {
            var l = document.createElement('label'), n = document.createElement('span'), r = document.createElement('input'), s = document.createElement('output');
            var f = x[6] || function (v) { return numero(v, Math.max(0, -Math.floor(Math.log10(x[3]) + 1e-9))); };
            l.className = 'pieza-control'; n.className = 'pieza-nombre'; n.innerHTML = x[0];
            r.type = 'range'; r.min = x[1]; r.max = x[2]; r.step = x[3]; r.value = x[4]; s.textContent = f(x[4]);
            r.addEventListener('input', function () { s.textContent = f(+r.value); x[5](+r.value); dibujar(); });
            l.append(n, r, s); mandos.append(l);
            D[i] = function (v) { r.value = v; s.textContent = f(+r.value); };
        });
        if (o.pulsar) {
            lienzo.style.cursor = 'pointer';
            var dentro = false, en = function (e) {
                var c = lienzo.getBoundingClientRect(), k = ancho_() / c.width;
                o.pulsar((e.clientX - c.left) * k, (e.clientY - c.top) * k); dibujar();
            };
            lienzo.addEventListener('pointerdown', function (e) { dentro = !!o.arrastrar; if (dentro && lienzo.setPointerCapture) { try { lienzo.setPointerCapture(e.pointerId); } catch (_) { /* nada */ } } en(e); });
            lienzo.addEventListener('pointermove', function (e) { if (dentro) { en(e); } });
            ['pointerup', 'pointercancel'].forEach(function (q) { lienzo.addEventListener(q, function () { dentro = false; }); });
        }
        var vivo = false, antes = 0, play;
        function parar() { vivo = false; if (play) { play.textContent = o.seguir || 'Seguir'; } }
        function latir(t) {
            if (!vivo) { return; }
            if (!div.isConnected) { return parar(); }
            if (t - antes >= (o.ritmo || 60)) { antes = t; var r = o.mover(); dibujar(); if (r === false) { return parar(); } }
            requestAnimationFrame(latir);
        }
        if (o.mover) {
            play = document.createElement('button');
            play.type = 'button'; play.className = 'pieza-boton'; play.textContent = o.seguir || 'Seguir';
            play.addEventListener('click', function () { if (vivo) { parar(); } else { vivo = true; play.textContent = 'Parar'; requestAnimationFrame(latir); } });
            fila.append(play);
        }
        (o.botones || []).forEach(function (x) {
            var b = document.createElement('button');
            b.type = 'button'; b.className = 'pieza-boton'; b.textContent = x[0];
            b.addEventListener('click', function () { x[1](b); dibujar(); });
            fila.append(b);
        });
        if (window.ResizeObserver) {
            var visto = 0;
            new ResizeObserver(function () { if (caja.clientWidth && caja.clientWidth !== visto) { visto = caja.clientWidth; dibujar(); } }).observe(caja);
        }
        return {dibujar: dibujar, lienzo: lienzo, info: info, parar: parar, poner: function (i, v) { D[i](v); }};
    };
    window.mesaDinamica.numero = numero;
    window.mesaDinamica.ejes = function (g, c, q) {
        var kx = (q.der - q.izq) / (q.x[1] - q.x[0]), ky = (q.aba - q.arr) / (q.y[1] - q.y[0]);
        var e = {x: function (v) { return q.izq + (v - q.x[0]) * kx; }, y: function (v) { return q.aba - (v - q.y[0]) * ky; }, ax: function (p) { return q.x[0] + (p - q.izq) / kx; }, ay: function (p) { return q.y[0] + (q.aba - p) / ky; }};
        g.save(); g.lineWidth = 1; g.strokeStyle = '#e6e8ec'; g.fillStyle = c.texto;
        if (q.nx !== null) { var m = marcas(q.x[0], q.x[1], Math.max(2, (q.der - q.izq) / 70)); m.v.forEach(function (v) { g.beginPath(); g.moveTo(e.x(v), q.arr); g.lineTo(e.x(v), q.aba); g.stroke(); g.fillText(numero(v, m.d), e.x(v), q.aba + 10); }); }
        if (q.ny !== null) { var k = marcas(q.y[0], q.y[1], Math.max(2, (q.aba - q.arr) / 45)); g.textAlign = 'right'; k.v.forEach(function (v) { g.beginPath(); g.moveTo(q.izq, e.y(v)); g.lineTo(q.der, e.y(v)); g.stroke(); g.fillText(numero(v, k.d), q.izq - 5, e.y(v)); }); }
        g.strokeStyle = '#b9bec7'; g.strokeRect(q.izq, q.arr, q.der - q.izq, q.aba - q.arr);
        g.font = 'italic 12px Georgia, serif'; g.textAlign = 'right';
        if (q.nx) { g.fillText(q.nx, q.der - 4, q.aba - 9); }
        if (q.ny) { g.textAlign = 'left'; g.fillText(q.ny, q.izq + 5, q.arr + 9); }
        g.restore();
        return e;
    };
    window.mesaDinamica.recorta = function (g, q) { g.save(); g.beginPath(); g.rect(q.izq, q.arr, q.der - q.izq, q.aba - q.arr); g.clip(); };
    window.mesaDinamica.fijo = function (s) { return function () { s = (s * 16807) % 2147483647; return s / 2147483647; }; };
})();
