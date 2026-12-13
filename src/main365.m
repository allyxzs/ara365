% ARA 365 -- Geometria riemanniana em Octave.
% Linguagem principal: Octave.
% Ponto de entrada (script): despacha os comandos da CLI para o
% núcleo em geometria365.m. A pagina HTML e o grafico SVG também
% nascem aqui (pagina365.m / grafico365.m); o Python só serve HTTP.

args = argv ();
raiz = fileparts (fileparts (mfilename ("fullpath")));
addpath (fullfile (raiz, "src"));

if (isempty (args))
  comando = "ajuda";
else
  comando = args{1};
endif
resto = args(2:end);

% Converte os argumentos restantes em números (erro claro se falhar).
function nums = numeros (celulas, esperado, uso)
  if (numel (celulas) != esperado)
    error ("uso: ./bin/ara365 %s", uso);
  endif
  nums = zeros (1, esperado);
  for i = 1:esperado
    v = str2double (celulas{i});
    if (isnan (v))
      error ("argumento não numérico: %s", celulas{i});
    endif
    nums(i) = v;
  endfor
endfunction

function imprime_ajuda ()
  printf ("ARA 365 - Geometria riemanniana em Octave\n");
  printf ("A curvatura manda no caminho\n\n");
  printf ("Uso: ./bin/ara365 <comando> [argumentos]\n\n");
  printf ("Comandos:\n");
  printf ("  demo                                  demonstração determinística\n");
  printf ("  test                                  roda a suíte de testes\n");
  printf ("  esfera R theta                        métrica, K e Christoffel da esfera\n");
  printf ("  toro R r theta                        curvatura do toro (theta em graus)\n");
  printf ("  catenoide u                           K=-sech^4(u), H=0\n");
  printf ("  paraboloide r                         K=1/(1+r^2)^2\n");
  printf ("  hiperbolico rho                       círculo geodésico com K=-1\n");
  printf ("  circulo modelo rho                    modelo: esfera|plano|hiperbolico\n");
  printf ("  distancia R lat1 lon1 lat2 lon2       geodésica e rumo inicial\n");
  printf ("  geodesica R lat1 lon1 lat2 lon2 t     ponto a fração t da rota\n");
  printf ("  exponencial R lat lon rumo dist       mapa exponencial na esfera\n");
  printf ("  triangulo R A B C                     excesso e área (Girard)\n");
  printf ("  gauss-bonnet esfera|toro              integral de K dA = 2*pi*chi\n");
  printf ("  grafico                               imprime o gráfico.svg\n");
  printf ("  pagina                                imprime a pagina HTML\n");
  printf ("  serve [--port 3650]                   servidor local (127.0.0.1)\n");
  printf ("  --version                             versão\n");
endfunction

try
  switch (comando)
    case {"--version", "versão", "-v"}
      printf ("ARA 365 1.0.0\n");

    case {"ajuda", "--help", "-h", "help"}
      imprime_ajuda ();

    case "demo"
      demo365 ();

    case "test"
      [total, falhas] = testes365 ();
      if (falhas > 0)
        exit (1);
      endif

    case "grafico"
      grafico365 ();

    case "pagina"
      pagina365 ();

    case "esfera"
      n = numeros (resto, 2, "esfera R theta");
      s = geometria365 ("esfera", n(1), n(2));
      br = @(x) formatacao365 ("br", x);
      printf ("Esfera de raio R=%s, colatitude theta=%s graus\n", ...
              br (s.R), br (s.theta_graus));
      printf ("métrica: ds^2 = %s dtheta^2 + %s dphi^2 (F=%s)\n", ...
              br (s.E), br (s.G), br (s.F));
      printf ("det g = %s, sqrt(det g) = %s\n", br (s.det_g), br (s.sqrt_det_g));
      printf ("curvatura gaussiana K = %s (= 1/R^2)\n", br (s.K));
      printf ("curvatura seccional = %s, Ricci escalar = %s (= 2K)\n", ...
              br (s.seccional), br (s.ricci_escalar));
      printf ("curvaturas principais k1 = k2 = %s, H = %s\n", br (s.k1), br (s.H));
      printf ("Christoffel: Gamma^theta_phiphi = %s\n", ...
              br (s.christ_theta_phiphi));
      printf ("Christoffel: Gamma^phi_thetaphi = %s\n", ...
              br (s.christ_phi_thetaphi));
      printf ("área = %s, circunferência = %s\n", br (s.area), ...
              br (s.circunferencia));
      printf ("Gauss-Bonnet: integral de K dA = %s (= 4*pi)\n", ...
              br (s.gauss_bonnet));

    case "toro"
      n = numeros (resto, 3, "toro R r theta");
      s = geometria365 ("toro", n(1), n(2), n(3));
      br = @(x) formatacao365 ("br", x);
      printf ("Toro R=%s, r=%s, theta=%s graus\n", br (s.R), br (s.r), ...
              br (s.theta_graus));
      printf ("métrica: ds^2 = %s dtheta^2 + %s dphi^2\n", br (s.E), br (s.G));
      printf ("curvaturas principais: k1 = %s, k2 = %s\n", br (s.k1), br (s.k2));
      printf ("curvatura gaussiana K = %s\n", br (s.K));
      printf ("curvatura seccional = %s, Ricci escalar = %s, H = %s\n", ...
              br (s.seccional), br (s.ricci_escalar), br (s.H));
      printf ("Christoffel: Gamma^theta_phiphi = %s\n", ...
              br (s.christ_theta_phiphi));
      printf ("Christoffel: Gamma^phi_thetaphi = %s\n", ...
              br (s.christ_phi_thetaphi));
      printf ("área = %s, integral de K dA = %s (chi=0)\n", br (s.area), ...
              br (s.gauss_bonnet));

    case "catenoide"
      n = numeros (resto, 1, "catenoide u");
      s = geometria365 ("catenoide", n(1));
      br = @(x) formatacao365 ("br", x);
      printf ("Catenoide em u=%s\n", br (s.u));
      printf ("métrica: ds^2 = %s (du^2 + dv^2)\n", br (s.E));
      printf ("curvaturas principais: k1 = %s, k2 = %s\n", br (s.k1), br (s.k2));
      printf ("curvatura gaussiana K = %s (= -sech^4(u))\n", br (s.K));
      printf ("H = %s (superfície mínima), Ricci escalar = %s\n", ...
              br (s.H), br (s.ricci_escalar));

    case "paraboloide"
      n = numeros (resto, 1, "paraboloide r");
      s = geometria365 ("paraboloide", n(1));
      br = @(x) formatacao365 ("br", x);
      printf ("Paraboloide z=(x^2+y^2)/2 em r=%s\n", br (s.r));
      printf ("curvatura gaussiana K = %s (= 1/(1+r^2)^2)\n", br (s.K));
      printf ("k1 = %s, k2 = %s, H = %s, Ricci escalar = %s\n", ...
              br (s.k1), br (s.k2), br (s.H), br (s.ricci_escalar));

    case "hiperbolico"
      n = numeros (resto, 1, "hiperbólico rho");
      s = geometria365 ("hiperbolico", n(1));
      br = @(x) formatacao365 ("br", x);
      printf ("Plano hiperbólico (K=-1, como a pseudoesfera), rho=%s\n", ...
              br (s.rho));
      printf ("círculo geodésico: comprimento = %s (euclidiano: %s)\n", ...
              br (s.comprimento), br (s.comprimento_euclidiano));
      printf ("área do disco geodésico = %s\n", br (s.area_disco));
      printf ("campo de Jacobi sinh(rho) = %s, Ricci escalar = %s\n", ...
              br (s.jacobi), br (s.ricci_escalar));

    case "circulo"
      if (numel (resto) != 2)
        error ("uso: ./bin/ara365 circulo esfera|plano|hiperbolico rho");
      endif
      rho = str2double (resto{2});
      if (isnan (rho))
        error ("argumento não numérico: %s", resto{2});
      endif
      s = geometria365 ("circulo", resto{1}, rho);
      br = @(x) formatacao365 ("br", x);
      printf ("Círculo geodésico no modelo %s (K=%s), rho=%s\n", ...
              s.modelo, br (s.K), br (s.rho));
      printf ("comprimento = %s (euclidiano: %s)\n", br (s.comprimento), ...
              br (s.comprimento_euclidiano));
      printf ("área do disco = %s, campo de Jacobi = %s\n", ...
              br (s.area_disco), br (s.jacobi));

    case "distancia"
      n = numeros (resto, 5, "distancia R lat1 lon1 lat2 lon2");
      s = geometria365 ("distancia", n(1), n(2), n(3), n(4), n(5));
      br = @(x) formatacao365 ("br", x);
      printf ("Distância geodésica (esfera R=%s): %s\n", br (s.R), ...
              br (s.distancia));
      printf ("ângulo central = %s graus (%s rad)\n", ...
              br (s.angulo_central_graus), br (s.angulo_central_rad));
      printf ("rumo inicial = %s graus (0=norte, 90=leste)\n", ...
              br (s.rumo_inicial_graus));

    case "geodesica"
      n = numeros (resto, 6, "geodesica R lat1 lon1 lat2 lon2 t");
      s = geometria365 ("geodesica", n(1), n(2), n(3), n(4), n(5), n(6));
      br = @(x) formatacao365 ("br", x);
      printf ("Ponto a fração t=%s da geodésica: lat %s, lon %s\n", ...
              br (s.t), br (s.lat), br (s.lon));
      printf ("distância total = %s, parcial = %s, rumo inicial = %s graus\n", ...
              br (s.distancia_total), br (s.distancia_parcial), ...
              br (s.rumo_inicial_graus));

    case "exponencial"
      n = numeros (resto, 5, "exponencial R lat lon rumo distância");
      s = geometria365 ("exponencial", n(1), n(2), n(3), n(4), n(5));
      br = @(x) formatacao365 ("br", x);
      printf ("Mapa exponencial (esfera R=%s): destino lat %s, lon %s\n", ...
              br (s.R), br (s.lat), br (s.lon));
      printf ("deslocamento angular = %s graus (%s rad)\n", ...
              br (s.delta_graus), br (s.delta_rad));

    case "triangulo"
      n = numeros (resto, 4, "triangulo R A B C");
      s = geometria365 ("triangulo", n(1), n(2), n(3), n(4));
      br = @(x) formatacao365 ("br", x);
      printf ("Triângulo esférico (R=%s): excesso = %s graus (%s rad)\n", ...
              br (s.R), br (s.excesso_graus), br (s.excesso_rad));
      printf ("área = %s (Girard: R^2 * excesso), fração da esfera = %s\n", ...
              br (s.area), br (s.fracao_da_esfera));
      printf ("holonomia do transporte paralelo = %s graus\n", ...
              br (s.holonomia_graus));

    case "gauss-bonnet"
      if (numel (resto) != 1)
        error ("uso: ./bin/ara365 gauss-bonnet esfera|toro");
      endif
      s = geometria365 ("gauss-bonnet", resto{1});
      br = @(x) formatacao365 ("br", x);
      printf ("Gauss-Bonnet (%s): integral de K dA = %s\n", ...
              s.superficie, br (s.integral));
      printf ("2*pi*chi = %s (chi=%d), erro numérico = %s\n", ...
              br (s.dois_pi_chi), s.euler, br (s.erro));

    % ---- API JSON (consumida pelo despachante web) ----
    case "api-esfera"
      n = numeros (resto, 2, "api-esfera R theta");
      s = geometria365 ("esfera", n(1), n(2));
      j = @(x) formatacao365 ("json", x);
      printf ("{\"superficie\":\"esfera\",\"R\":%s,\"theta_graus\":%s,", ...
              j (s.R), j (s.theta_graus));
      printf ("\"E\":%s,\"G\":%s,\"det_g\":%s,\"K\":%s,\"seccional\":%s,", ...
              j (s.E), j (s.G), j (s.det_g), j (s.K), j (s.seccional));
      printf ("\"ricci_escalar\":%s,\"k1\":%s,\"k2\":%s,\"H\":%s,", ...
              j (s.ricci_escalar), j (s.k1), j (s.k2), j (s.H));
      printf ("\"christ_theta_phiphi\":%s,\"christ_phi_thetaphi\":%s,", ...
              j (s.christ_theta_phiphi), j (s.christ_phi_thetaphi));
      printf ("\"area\":%s,\"gauss_bonnet\":%s}\n", j (s.area), ...
              j (s.gauss_bonnet));

    case "api-toro"
      n = numeros (resto, 3, "api-toro R r theta");
      s = geometria365 ("toro", n(1), n(2), n(3));
      j = @(x) formatacao365 ("json", x);
      printf ("{\"superficie\":\"toro\",\"R\":%s,\"r\":%s,\"theta_graus\":%s,", ...
              j (s.R), j (s.r), j (s.theta_graus));
      printf ("\"E\":%s,\"G\":%s,\"K\":%s,\"seccional\":%s,", ...
              j (s.E), j (s.G), j (s.K), j (s.seccional));
      printf ("\"ricci_escalar\":%s,\"k1\":%s,\"k2\":%s,\"H\":%s,", ...
              j (s.ricci_escalar), j (s.k1), j (s.k2), j (s.H));
      printf ("\"christ_theta_phiphi\":%s,\"christ_phi_thetaphi\":%s,", ...
              j (s.christ_theta_phiphi), j (s.christ_phi_thetaphi));
      printf ("\"area\":%s,\"gauss_bonnet\":%s}\n", j (s.area), ...
              j (s.gauss_bonnet));

    case "api-distancia"
      n = numeros (resto, 5, "api-distancia R lat1 lon1 lat2 lon2");
      s = geometria365 ("distancia", n(1), n(2), n(3), n(4), n(5));
      j = @(x) formatacao365 ("json", x);
      printf ("{\"R\":%s,\"distancia\":%s,\"angulo_central_graus\":%s,", ...
              j (s.R), j (s.distancia), j (s.angulo_central_graus));
      printf ("\"angulo_central_rad\":%s,\"rumo_inicial_graus\":%s}\n", ...
              j (s.angulo_central_rad), j (s.rumo_inicial_graus));

    case "api-exponencial"
      n = numeros (resto, 5, "api-exponencial R lat lon rumo distância");
      s = geometria365 ("exponencial", n(1), n(2), n(3), n(4), n(5));
      j = @(x) formatacao365 ("json", x);
      printf ("{\"R\":%s,\"lat\":%s,\"lon\":%s,\"delta_graus\":%s,", ...
              j (s.R), j (s.lat), j (s.lon), j (s.delta_graus));
      printf ("\"delta_rad\":%s}\n", j (s.delta_rad));

    otherwise
      fprintf (2, "Erro: comando desconhecido: %s\n", comando);
      imprime_ajuda ();
      exit (1);
  endswitch
catch err
  fprintf (2, "Erro: %s\n", err.message);
  exit (1);
end_try_catch
