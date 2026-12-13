% ARA 365 -- página HTML gerada pelo núcleo Octave, no feitio de
% uma carta nautica antiga: pergaminho, azul-marinho, rosa dos
% ventos, linhas de rumo, sondagens e moldura dupla de carta.
% Linguagem principal: Octave.

function pagina365 ()
  esfera2 = geometria365 ("esfera", 2, 60);
  toro_fora = geometria365 ("toro", 3, 1, 0);
  toro_dentro = geometria365 ("toro", 3, 1, 180);
  cat0 = geometria365 ("catenoide", 0);
  hip1 = geometria365 ("hiperbolico", 1);
  rota = geometria365 ("distancia", 6371, -23.55, -46.63, -22.91, -43.17);
  gb = geometria365 ("gauss-bonnet", "esfera");
  br = @(x) formatacao365 ("br", x);
  br2 = @(x) formatacao365 ("br2", x);

  printf ("<!DOCTYPE html>\n<html lang=\"pt-BR\">\n<head>\n<meta charset=\"utf-8\">\n");
  printf ("<title>ARA 365 - Geometria riemanniana</title>\n<style>\n");
  printf ("body{margin:0;background:#e8dcc0;color:#14304f;font-family:Georgia,'Times New Roman',serif}\n");
  printf (".carta{max-width:880px;margin:24px auto;background:#f3ead3;border:2px solid #14304f;outline:1px solid #14304f;outline-offset:5px;padding:34px 42px 40px;position:relative}\n");
  printf (".coordenadas{display:flex;justify-content:space-between;font-size:12px;letter-spacing:2px;color:#5b6b7a;border-bottom:1px solid #b9a888;padding-bottom:8px}\n");
  printf ("h1{font-size:40px;margin:14px 0 2px;font-weight:normal;letter-spacing:1px}\n");
  printf (".slogan{font-style:italic;font-size:18px;margin:0 0 6px}\n");
  printf (".regua{border-top:3px double #14304f;margin:16px 0}\n");
  printf ("h2{font-size:20px;font-weight:normal;border-bottom:1px solid #b9a888;padding-bottom:4px;margin:28px 0 10px}\n");
  printf ("p{line-height:1.55}\n");
  printf ("table{border-collapse:collapse;width:100%%;font-size:15px}\n");
  printf ("th,td{border-bottom:1px dotted #8a7a5c;padding:6px 8px;text-align:left}\n");
  printf ("td.num,th.num{text-align:right;font-variant-numeric:tabular-nums}\n");
  printf ("form{border:1px solid #14304f;padding:14px 16px;margin:12px 0;background:#efe3c8}\n");
  printf ("label{display:inline-block;margin:4px 12px 4px 0;font-size:14px}\n");
  printf ("input{width:76px;font-family:inherit;font-size:14px;padding:3px 5px;border:1px solid #8a7a5c;background:#fbf6e9;color:#14304f}\n");
  printf ("button{font-family:inherit;font-size:14px;padding:5px 16px;background:#14304f;color:#f3ead3;border:1px solid #14304f;cursor:pointer}\n");
  printf (".rosa{float:right;margin:6px 0 10px 18px}\n");
  printf (".nota{font-size:13px;font-style:italic;color:#44586c}\n");
  printf ("code{background:#efe3c8;padding:1px 5px}\n");
  printf ("</style>\n</head>\n<body>\n<main class=\"carta\">\n");
  printf ("<div class=\"coordenadas\"><span>23&deg;33'S</span><span>CARTA N&ordm; 365</span><span>46&deg;38'W</span></div>\n");

  % Rosa dos ventos em SVG, desenhada pelo núcleo.
  printf ("<svg class=\"rosa\" width=\"150\" height=\"150\" viewBox=\"0 0 150 150\" aria-label=\"Rosa dos ventos\">\n");
  for k = 0:15
    ang = k * pi / 8;
    printf ("<line x1=\"75\" y1=\"75\" x2=\"%.1f\" y2=\"%.1f\" stroke=\"#b9a888\" stroke-width=\"0.6\"/>\n", ...
            75 + 72 * cos (ang), 75 + 72 * sin (ang));
  endfor
  printf ("<circle cx=\"75\" cy=\"75\" r=\"52\" fill=\"none\" stroke=\"#14304f\" stroke-width=\"0.8\"/>\n");
  printf ("<circle cx=\"75\" cy=\"75\" r=\"30\" fill=\"none\" stroke=\"#14304f\" stroke-width=\"0.5\"/>\n");
  for k = 0:7
    ang = k * pi / 4 - pi / 2;
    if (mod (k, 2) == 0)
      r = 52; cor = "#14304f";
    else
      r = 34; cor = "#8c2f26";
    endif
    printf ("<polygon points=\"%.1f,%.1f %.1f,%.1f %.1f,%.1f\" fill=\"%s\"/>\n", ...
            75 + r * cos (ang), 75 + r * sin (ang), ...
            75 + 7 * cos (ang + 0.22), 75 + 7 * sin (ang + 0.22), ...
            75 + 7 * cos (ang - 0.22), 75 + 7 * sin (ang - 0.22), cor);
  endfor
  printf ("<text x=\"75\" y=\"14\" text-anchor=\"middle\" font-family=\"Georgia, serif\" font-size=\"15\" fill=\"#14304f\">N</text>\n");
  printf ("<text x=\"75\" y=\"145\" text-anchor=\"middle\" font-family=\"Georgia, serif\" font-size=\"12\" fill=\"#14304f\">S</text>\n");
  printf ("<text x=\"142\" y=\"79\" text-anchor=\"middle\" font-family=\"Georgia, serif\" font-size=\"12\" fill=\"#14304f\">E</text>\n");
  printf ("<text x=\"8\" y=\"79\" text-anchor=\"middle\" font-family=\"Georgia, serif\" font-size=\"12\" fill=\"#14304f\">W</text>\n");
  printf ("</svg>\n");

  printf ("<h1>ARA 365</h1>\n");
  printf ("<p class=\"slogan\">A curvatura manda no caminho</p>\n");
  printf ("<p>Geometria riemanniana em Octave, na forma de carta de navegação: ");
  printf ("métrica, símbolos de Christoffel, curvatura gaussiana e seccional, ");
  printf ("Ricci escalar, geodésicas, mapa exponencial e Gauss-Bonnet. ");
  printf ("Numa carta antiga, as sondagens dizem a profundidade; aqui, dizem a curvatura.</p>\n");
  printf ("<div class=\"regua\"></div>\n");

  printf ("<h2>Sondagens de curvatura</h2>\n<table>\n");
  printf ("<tr><th>Superfície</th><th class=\"num\">K</th><th class=\"num\">Ricci escalar (2K)</th><th>Leitura</th></tr>\n");
  linha_sondagem ("Esfera R=2", esfera2.K, esfera2.ricci_escalar, ...
                  "curvatura constante positiva");
  linha_sondagem ("Toro R=3, r=1 (equador externo)", toro_fora.K, ...
                  toro_fora.ricci_escalar, "parece esfera por fora");
  linha_sondagem ("Toro R=3, r=1 (equador interno)", toro_dentro.K, ...
                  toro_dentro.ricci_escalar, "sela: sinais opostos");
  linha_sondagem ("Catenoide na garganta (u=0)", cat0.K, ...
                  cat0.ricci_escalar, "mínima: H=0, K&lt;0");
  linha_sondagem ("Plano hiperbólico (pseudoesfera)", hip1.K, ...
                  hip1.ricci_escalar, "curvatura constante negativa");
  printf ("</table>\n");
  printf ("<p class=\"nota\">Gauss-Bonnet na esfera unitária: integral de K dA = %s = 4&pi; (2&pi;&chi;, &chi;=2), conferida por integração numérica no núcleo.</p>\n", ...
          br (gb.integral));

  printf ("<h2>Rota de círculo máximo</h2>\n");
  printf ("<p>São Paulo (-23,55; -46,63) a Rio de Janeiro (-22,91; -43,17), ");
  printf ("na esfera de raio 6371 km: distância geodésica de <strong>%s km</strong>, ", ...
          br2 (rota.distancia));
  printf ("rumo inicial de %s&deg; e ângulo central de %s&deg;. ", ...
          br2 (rota.rumo_inicial_graus), br2 (rota.angulo_central_graus));
  printf ("É a geodésica — o caminho mais curto — e não a linha reta da carta.</p>\n");

  printf ("<h2>Consultar a carta (API JSON)</h2>\n");
  printf ("<form method=\"get\" action=\"/api/esfera\">\n");
  printf ("<strong>Esfera</strong> <label>R <input name=\"R\" value=\"2\"></label>");
  printf ("<label>theta (graus) <input name=\"theta\" value=\"60\"></label>");
  printf ("<button type=\"submit\">Sondar</button></form>\n");
  printf ("<form method=\"get\" action=\"/api/toro\">\n");
  printf ("<strong>Toro</strong> <label>R <input name=\"R\" value=\"3\"></label>");
  printf ("<label>r <input name=\"r\" value=\"1\"></label>");
  printf ("<label>theta (graus) <input name=\"theta\" value=\"180\"></label>");
  printf ("<button type=\"submit\">Sondar</button></form>\n");
  printf ("<form method=\"get\" action=\"/api/distancia\">\n");
  printf ("<strong>Distância</strong> <label>R <input name=\"R\" value=\"6371\"></label>");
  printf ("<label>lat1 <input name=\"lat1\" value=\"-23.55\"></label>");
  printf ("<label>lon1 <input name=\"lon1\" value=\"-46.63\"></label>");
  printf ("<label>lat2 <input name=\"lat2\" value=\"-22.91\"></label>");
  printf ("<label>lon2 <input name=\"lon2\" value=\"-43.17\"></label>");
  printf ("<button type=\"submit\">Traçar rota</button></form>\n");
  printf ("<form method=\"get\" action=\"/api/exponencial\">\n");
  printf ("<strong>Mapa exponencial</strong> <label>R <input name=\"R\" value=\"1\"></label>");
  printf ("<label>lat <input name=\"lat\" value=\"0\"></label>");
  printf ("<label>lon <input name=\"lon\" value=\"0\"></label>");
  printf ("<label>rumo (graus) <input name=\"rumo\" value=\"90\"></label>");
  printf ("<label>distância <input name=\"distancia\" value=\"1.047198\"></label>");
  printf ("<button type=\"submit\">Navegar</button></form>\n");

  printf ("<h2>Gráfico de sondagens</h2>\n");
  printf ("<p><img src=\"/api/grafico.svg\" alt=\"Curvatura do toro e do catenoide\" width=\"760\"></p>\n");
  printf ("<p class=\"nota\">ARA 365, de allyxzs. Núcleo em Octave; esta página é gerada pelo próprio núcleo. ");
  printf ("Servidor local, somente em 127.0.0.1, porta 3650.</p>\n");
  printf ("<div class=\"coordenadas\"><span>SONDAGENS EM UNIDADES DE 1/R&sup2;</span><span>LEVANTAMENTO DE 2026</span><span>ESCALA 1:365</span></div>\n");
  printf ("</main>\n</body>\n</html>\n");
endfunction

function linha_sondagem (nome, K, ricci, leitura)
  printf ("<tr><td>%s</td><td class=\"num\">%s</td><td class=\"num\">%s</td><td>%s</td></tr>\n", ...
          nome, formatacao365 ("br", K), formatacao365 ("br", ricci), leitura);
endfunction
