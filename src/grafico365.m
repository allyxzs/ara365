% ARA 365 -- gráfico.svg gerado pelo nucleo Octave: curvatura
% gaussiana do toro (R=3, r=1) e do catenoide, desenhadas como
% sondagens numa carta nautica antiga (azul-marinho sobre pergaminho,
% rosa dos ventos, linhas de rumo). Saida determinística.
% Linguagem principal: Octave.

function grafico365 ()
  tinta = "#14304f";
  vermelho = "#8c2f26";
  pergaminho = "#f3ead3";
  linha_fraca = "#b9a888";

  printf ("<svg xmlns=\"http://www.w3.org/2000/svg\" width=\"820\" height=\"460\" viewBox=\"0 0 820 460\">\n");
  printf ("<rect x=\"0\" y=\"0\" width=\"820\" height=\"460\" fill=\"%s\"/>\n", pergaminho);
  printf ("<rect x=\"10\" y=\"10\" width=\"800\" height=\"440\" fill=\"none\" stroke=\"%s\" stroke-width=\"2\"/>\n", tinta);
  printf ("<rect x=\"16\" y=\"16\" width=\"788\" height=\"428\" fill=\"none\" stroke=\"%s\" stroke-width=\"0.7\"/>\n", tinta);

  % Linhas de rumo saindo da rosa dos ventos (canto superior direito).
  cx = 748; cy = 78;
  for k = 0:15
    ang = k * pi / 8;
    printf ("<line x1=\"%.1f\" y1=\"%.1f\" x2=\"%.1f\" y2=\"%.1f\" stroke=\"%s\" stroke-width=\"0.5\"/>\n", ...
            cx, cy, cx + 620 * cos (ang), cy + 620 * sin (ang), linha_fraca);
  endfor
  rosa_dos_ventos (cx, cy, 34, tinta, vermelho);

  printf ("<text x=\"42\" y=\"52\" font-family=\"Georgia, serif\" font-size=\"21\" fill=\"%s\">Sondagens de curvatura</text>\n", tinta);
  printf ("<text x=\"42\" y=\"74\" font-family=\"Georgia, serif\" font-size=\"13\" font-style=\"italic\" fill=\"%s\">ARA 365 - a curvatura manda no caminho</text>\n", tinta);

  % Painel 1: K do toro em funcao de theta (graus).
  painel (42, 110, 350, 250, tinta, linha_fraca, ...
          "toro R=3, r=1: K(theta)", "theta (graus)");
  % eixo K: de -0,6 a 0,4 ; eixo theta: 0 a 360
  x0 = 42; y0 = 110; larg = 350; alt = 250;
  y_zero = y0 + alt * (0.4 / 1.0);
  printf ("<line x1=\"%d\" y1=\"%.1f\" x2=\"%d\" y2=\"%.1f\" stroke=\"%s\" stroke-width=\"0.8\" stroke-dasharray=\"5 4\"/>\n", ...
          x0, y_zero, x0 + larg, y_zero, tinta);
  printf ("<text x=\"%d\" y=\"%.1f\" font-family=\"Georgia, serif\" font-size=\"11\" fill=\"%s\">K=0</text>\n", ...
          x0 + 4, y_zero - 5, tinta);
  pontos = "";
  for i = 0:72
    theta = i * 5;
    s = geometria365 ("toro", 3, 1, theta);
    x = x0 + larg * theta / 360;
    y = y0 + alt * (0.4 - s.K) / 1.0;
    pontos = [pontos, sprintf("%.1f,%.1f ", x, y)];
  endfor
  printf ("<polyline points=\"%s\" fill=\"none\" stroke=\"%s\" stroke-width=\"2.2\"/>\n", ...
          strtrim (pontos), vermelho);
  % sondagens anotadas: equador externo e interno
  s0 = geometria365 ("toro", 3, 1, 0);
  s180 = geometria365 ("toro", 3, 1, 180);
  y_ext = y0 + alt * (0.4 - s0.K);
  y_int = y0 + alt * (0.4 - s180.K);
  printf ("<circle cx=\"%d\" cy=\"%.1f\" r=\"3.5\" fill=\"%s\"/>\n", x0, y_ext, tinta);
  printf ("<text x=\"%d\" y=\"%.1f\" font-family=\"Georgia, serif\" font-size=\"12\" fill=\"%s\">fora: +0,250</text>\n", ...
          x0 + 8, y_ext - 6, tinta);
  printf ("<circle cx=\"%.1f\" cy=\"%.1f\" r=\"3.5\" fill=\"%s\"/>\n", ...
          x0 + larg / 2, y_int, tinta);
  printf ("<text x=\"%.1f\" y=\"%.1f\" font-family=\"Georgia, serif\" font-size=\"12\" fill=\"%s\">dentro: -0,500</text>\n", ...
          x0 + larg / 2 - 34, y_int + 20, tinta);
  for theta = [0, 90, 180, 270, 360]
    x = x0 + larg * theta / 360;
    printf ("<text x=\"%.1f\" y=\"%d\" font-family=\"Georgia, serif\" font-size=\"11\" text-anchor=\"middle\" fill=\"%s\">%d</text>\n", ...
            x, y0 + alt + 16, tinta, theta);
  endfor

  % Painel 2: K do catenoide em funcao de u (-2 a 2), sempre negativo.
  painel (452, 110, 310, 250, tinta, linha_fraca, ...
          "catenoide: K(u) = -sech^4(u)", "u");
  x0 = 452; larg = 310;
  y_zero = y0 + alt * (0.15 / 1.25);
  printf ("<line x1=\"%d\" y1=\"%.1f\" x2=\"%d\" y2=\"%.1f\" stroke=\"%s\" stroke-width=\"0.8\" stroke-dasharray=\"5 4\"/>\n", ...
          x0, y_zero, x0 + larg, y_zero, tinta);
  printf ("<text x=\"%d\" y=\"%.1f\" font-family=\"Georgia, serif\" font-size=\"11\" fill=\"%s\">K=0</text>\n", ...
          x0 + 4, y_zero - 5, tinta);
  pontos = "";
  for i = 0:80
    u = -2 + i * 0.05;
    s = geometria365 ("catenoide", u);
    x = x0 + larg * (u + 2) / 4;
    y = y0 + alt * (0.15 - s.K) / 1.25;
    pontos = [pontos, sprintf("%.1f,%.1f ", x, y)];
  endfor
  printf ("<polyline points=\"%s\" fill=\"none\" stroke=\"%s\" stroke-width=\"2.2\"/>\n", ...
          strtrim (pontos), tinta);
  sc = geometria365 ("catenoide", 0);
  y_c = y0 + alt * (0.15 - sc.K) / 1.25;
  printf ("<circle cx=\"%.1f\" cy=\"%.1f\" r=\"3.5\" fill=\"%s\"/>\n", ...
          x0 + larg / 2, y_c, vermelho);
  printf ("<text x=\"%.1f\" y=\"%.1f\" font-family=\"Georgia, serif\" font-size=\"12\" fill=\"%s\">garganta: -1,000</text>\n", ...
          x0 + larg / 2 - 52, y_c + 20, tinta);
  for u = [-2, -1, 0, 1, 2]
    x = x0 + larg * (u + 2) / 4;
    printf ("<text x=\"%.1f\" y=\"%d\" font-family=\"Georgia, serif\" font-size=\"11\" text-anchor=\"middle\" fill=\"%s\">%d</text>\n", ...
            x, y0 + alt + 16, tinta, u);
  endfor

  printf ("<text x=\"42\" y=\"424\" font-family=\"Georgia, serif\" font-size=\"12\" font-style=\"italic\" fill=\"%s\">No toro a curvatura muda de sinal e a integral total é zero (Gauss-Bonnet, chi = 0); no catenoide, K &lt; 0 em toda parte.</text>\n", tinta);
  printf ("</svg>\n");
endfunction

function painel (x, y, larg, alt, tinta, fraca, titulo, eixo)
  % Grade de lat/long da carta, de 1/5 em 1/5.
  for i = 0:5
    gx = x + larg * i / 5;
    gy = y + alt * i / 5;
    printf ("<line x1=\"%.1f\" y1=\"%d\" x2=\"%.1f\" y2=\"%d\" stroke=\"%s\" stroke-width=\"0.5\"/>\n", ...
            gx, y, gx, y + alt, fraca);
    printf ("<line x1=\"%d\" y1=\"%.1f\" x2=\"%d\" y2=\"%.1f\" stroke=\"%s\" stroke-width=\"0.5\"/>\n", ...
            x, gy, x + larg, gy, fraca);
  endfor
  printf ("<rect x=\"%d\" y=\"%d\" width=\"%d\" height=\"%d\" fill=\"none\" stroke=\"%s\" stroke-width=\"1.2\"/>\n", ...
          x, y, larg, alt, tinta);
  printf ("<text x=\"%d\" y=\"%d\" font-family=\"Georgia, serif\" font-size=\"14\" fill=\"%s\">%s</text>\n", ...
          x, y - 10, tinta, titulo);
  printf ("<text x=\"%.1f\" y=\"%d\" font-family=\"Georgia, serif\" font-size=\"11\" font-style=\"italic\" text-anchor=\"middle\" fill=\"%s\">%s</text>\n", ...
          x + larg / 2, y + alt + 34, tinta, eixo);
endfunction

function rosa_dos_ventos (cx, cy, raio, tinta, vermelho)
  % Oito pontas alternadas (cardeais longas, colaterais curtas).
  for k = 0:7
    ang = k * pi / 4 - pi / 2;
    if (mod (k, 2) == 0)
      r = raio;
      cor = tinta;
    else
      r = raio * 0.62;
      cor = vermelho;
    endif
    largura = 0.16;
    x1 = cx + r * cos (ang);
    y1 = cy + r * sin (ang);
    x2 = cx + raio * 0.18 * cos (ang + largura);
    y2 = cy + raio * 0.18 * sin (ang + largura);
    x3 = cx + raio * 0.18 * cos (ang - largura);
    y3 = cy + raio * 0.18 * sin (ang - largura);
    printf ("<polygon points=\"%.1f,%.1f %.1f,%.1f %.1f,%.1f\" fill=\"%s\"/>\n", ...
            x1, y1, x2, y2, x3, y3, cor);
  endfor
  printf ("<circle cx=\"%d\" cy=\"%d\" r=\"4\" fill=\"none\" stroke=\"%s\" stroke-width=\"1.2\"/>\n", ...
          cx, cy, tinta);
  printf ("<text x=\"%d\" y=\"%d\" font-family=\"Georgia, serif\" font-size=\"13\" text-anchor=\"middle\" fill=\"%s\">N</text>\n", ...
          cx, cy - raio - 6, tinta);
endfunction
