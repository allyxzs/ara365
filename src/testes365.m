% ARA 365 -- testes do núcleo Octave (âncoras conferidas antes em
% Python: esfera, toro, catenoide, hiperbólico, Gauss-Bonnet,
% geodésicas, mapa exponencial e Christoffel).
% Linguagem principal: Octave.

function [total, falhas] = testes365 ()
  global ARA365_TOTAL ARA365_FALHAS;
  ARA365_TOTAL = 0;
  ARA365_FALHAS = 0;
  tol = 1e-9;

  % --- Esfera: K = 1/R^2, métrica, Christoffel, Ricci ---
  e1 = geometria365 ("esfera", 1, 60);
  confere ("esfera R=1 K=1", e1.K, 1, tol);
  confere ("esfera R=1 seccional=K", e1.seccional, 1, tol);
  confere ("esfera R=1 Ricci escalar=2", e1.ricci_escalar, 2, tol);
  confere ("esfera R=1 k1=1", e1.k1, 1, tol);
  confere ("esfera R=1 H=1", e1.H, 1, tol);
  confere ("esfera R=1 área=4pi", e1.area, 4 * pi, 1e-12);
  confere ("esfera R=1 circunferência=2pi", e1.circunferencia, 2 * pi, 1e-12);
  e2 = geometria365 ("esfera", 2, 60);
  confere ("esfera R=2 K=1/4", e2.K, 0.25, tol);
  confere ("esfera R=2 Ricci escalar=1/2", e2.ricci_escalar, 0.5, tol);
  confere ("esfera R=0,5 K=4", geometria365 ("esfera", 0.5, 30).K, 4, tol);
  confere ("métrica esfera E=R^2", e2.E, 4, tol);
  confere ("métrica esfera G=R^2 sin^2(60)=3", e2.G, 3, 1e-12);
  confere ("métrica esfera F=0", e2.F, 0, tol);
  confere ("det g esfera =12", e2.det_g, 12, 1e-12);
  confere ("sqrt det g esfera", e2.sqrt_det_g, sqrt (12), 1e-12);
  confere ("Christoffel esfera Gamma^theta_phiphi(60)=-0,433013", ...
           e2.christ_theta_phiphi, -0.4330127018922193, 1e-12);
  confere ("Christoffel esfera Gamma^phi_thetaphi(60)=cot60", ...
           e2.christ_phi_thetaphi, 0.5773502691896258, 1e-12);
  e90 = geometria365 ("esfera", 3, 90);
  confere ("Christoffel no equador: Gamma^theta_phiphi=0", ...
           e90.christ_theta_phiphi, 0, 1e-12);
  confere ("Christoffel no equador: Gamma^phi_thetaphi=0", ...
           e90.christ_phi_thetaphi, 0, 1e-12);
  confere ("métrica no equador G=R^2", e90.G, 9, tol);
  confere ("esfera euler=2", e1.euler, 2, tol);

  % --- Toro: sinal de K, principais, Christoffel, área ---
  t0 = geometria365 ("toro", 3, 1, 0);
  t90 = geometria365 ("toro", 3, 1, 90);
  t180 = geometria365 ("toro", 3, 1, 180);
  confere ("toro K(0)=+0,25", t0.K, 0.25, tol);
  confere ("toro K(90)=0", t90.K, 0, 1e-12);
  confere ("toro K(180)=-0,5", t180.K, -0.5, tol);
  confere ("toro k1=1/r=1", t0.k1, 1, tol);
  confere ("toro k2(0)=1/(R+r)", t0.k2, 0.25, tol);
  confere ("toro k2(180)=-1/(R-r)", t180.k2, -0.5, tol);
  confere ("toro H(0)=0,625", t0.H, 0.625, tol);
  confere ("toro H(180)=0,25", t180.H, 0.25, tol);
  confere ("toro Ricci escalar(180)=-1", t180.ricci_escalar, -1, tol);
  confere ("toro métrica E=r^2", t0.E, 1, tol);
  confere ("toro métrica G(0)=(R+r)^2", t0.G, 16, tol);
  confere ("toro métrica G(180)=(R-r)^2", t180.G, 4, tol);
  confere ("toro área=4pi^2 R r", t0.area, 4 * pi ^ 2 * 3, 1e-12);
  t60 = geometria365 ("toro", 3, 1, 60);
  confere ("Christoffel toro Gamma^theta_phiphi(60)", ...
           t60.christ_theta_phiphi, 3.031088913245535, 1e-12);
  confere ("Christoffel toro Gamma^phi_thetaphi(60)", ...
           t60.christ_phi_thetaphi, -0.24743582965269675, 1e-12);
  confere ("toro euler=0", t0.euler, 0, tol);
  confere ("toro K(270)=0", geometria365 ("toro", 3, 1, 270).K, 0, 1e-12);

  % --- Catenoide, paraboloide, hiperbólico ---
  c0 = geometria365 ("catenoide", 0);
  confere ("catenoide K(0)=-1", c0.K, -1, tol);
  confere ("catenoide H(0)=0 (mínima)", c0.H, 0, tol);
  confere ("catenoide k1(0)=1", c0.k1, 1, tol);
  confere ("catenoide k2(0)=-1", c0.k2, -1, tol);
  confere ("catenoide K(1)=-sech^4(1)", ...
           geometria365 ("catenoide", 1).K, -0.1763784476141347, 1e-12);
  confere ("catenoide K(0,5)", ...
           geometria365 ("catenoide", 0.5).K, -0.6185000366872468, 1e-12);
  confere ("catenoide K par: K(-1)=K(1)", ...
           geometria365 ("catenoide", -1).K, ...
           geometria365 ("catenoide", 1).K, 1e-15);
  confere ("catenoide K<0 longe da garganta", ...
           geometria365 ("catenoide", 2).K, -0.0049915390524325216, 1e-12);
  confere ("paraboloide K(0)=1", geometria365 ("paraboloide", 0).K, 1, tol);
  confere ("paraboloide K(1)=1/4", geometria365 ("paraboloide", 1).K, 0.25, tol);
  confere ("paraboloide K(2)=1/25", geometria365 ("paraboloide", 2).K, 0.04, tol);
  h1 = geometria365 ("hiperbolico", 1);
  confere ("hiperbólico K=-1", h1.K, -1, tol);
  confere ("hiperbólico Ricci escalar=-2", h1.ricci_escalar, -2, tol);
  confere ("hiperbólico C(1)=2pi sinh(1)", h1.comprimento, ...
           7.384006872882645, 1e-12);
  confere ("hiperbólico área disco(1)", h1.area_disco, ...
           3.412276265284902, 1e-12);
  confere ("hiperbólico Jacobi=sinh(1)", h1.jacobi, 1.1752011936438014, 1e-12);

  % --- Círculos geodésicos nos três modelos ---
  ce = geometria365 ("circulo", "esfera", 1);
  cp = geometria365 ("circulo", "plano", 1);
  confere ("círculo esfera C(1)=2pi sin(1)", ce.comprimento, ...
           5.287118128162912, 1e-12);
  confere ("círculo esfera área(1)", ce.area_disco, 2.88836579751364, 1e-12);
  confere ("círculo plano C(1)=2pi", cp.comprimento, 2 * pi, 1e-12);
  confere ("círculo plano área(1)=pi", cp.area_disco, pi, 1e-12);
  confere ("ordem C: esfera<plano<hiperbólico", ...
           double (ce.comprimento < cp.comprimento && ...
                   cp.comprimento < h1.comprimento), 1, tol);
  confere ("círculo rho=0 tem C=0", ...
           geometria365 ("circulo", "esfera", 0).comprimento, 0, tol);

  % --- Gauss-Bonnet numérico ---
  gb_e = geometria365 ("gauss-bonnet", "esfera");
  gb_t = geometria365 ("gauss-bonnet", "toro");
  confere ("Gauss-Bonnet esfera integral=4pi", gb_e.integral, 4 * pi, 1e-9);
  confere ("Gauss-Bonnet esfera 2pi chi=4pi", gb_e.dois_pi_chi, 4 * pi, 1e-12);
  confere ("Gauss-Bonnet toro integral=0", gb_t.integral, 0, 1e-9);
  confere ("Gauss-Bonnet toro 2pi chi=0", gb_t.dois_pi_chi, 0, tol);
  confere ("Gauss-Bonnet esfera R=2 integral=4pi", e2.gauss_bonnet, ...
           4 * pi, 1e-9);
  confere ("Gauss-Bonnet toro integral embutida=0", t0.gauss_bonnet, 0, 1e-9);

  % --- Distância geodésica e rumo ---
  d_eq = geometria365 ("distancia", 1, 0, 0, 0, 90);
  confere ("distância equador 90 graus = pi/2", d_eq.distancia, pi / 2, 1e-12);
  confere ("ângulo central 90 graus", d_eq.angulo_central_graus, 90, 1e-9);
  confere ("rumo para leste = 90", d_eq.rumo_inicial_graus, 90, 1e-9);
  d_n = geometria365 ("distancia", 2, 0, 0, 60, 0);
  confere ("distância R=2, 60 graus = 2pi/3", d_n.distancia, ...
           2.0943951023931953, 1e-12);
  confere ("rumo para norte = 0", d_n.rumo_inicial_graus, 0, 1e-9);
  d_sp = geometria365 ("distancia", 6371, -23.55, -46.63, -22.91, -43.17);
  confere ("São Paulo->Rio ~360,62 km", d_sp.distancia, ...
           360.6238809880915, 1e-9);
  confere ("distância de um ponto a si mesmo = 0", ...
           geometria365 ("distancia", 1, 10, 20, 10, 20).distancia, 0, 1e-12);
  confere ("antípodas: distância = pi R", ...
           geometria365 ("distancia", 1, 0, 0, 0, 180).distancia, pi, 1e-9);

  % --- Mapa exponencial e geodésica (slerp) ---
  x1 = geometria365 ("exponencial", 1, 0, 0, 90, pi / 3);
  confere ("exp leste pi/3: lat=0", x1.lat, 0, 1e-9);
  confere ("exp leste pi/3: lon=60", x1.lon, 60, 1e-9);
  x2 = geometria365 ("exponencial", 1, 0, 0, 0, pi / 6);
  confere ("exp norte pi/6: lat=30", x2.lat, 30, 1e-9);
  confere ("exp norte pi/6: lon=0", x2.lon, 0, 1e-9);
  x3 = geometria365 ("exponencial", 1, 0, 170, 90, pi / 6);
  confere ("exp cruza antimeridiano: lon=-160", x3.lon, -160, 1e-9);
  % Ida e volta: exp depois distância devolve o comprimento do vetor.
  x4 = geometria365 ("exponencial", 6371, -23.55, -46.63, 80, 360.623881);
  d_volta = geometria365 ("distancia", 6371, -23.55, -46.63, x4.lat, x4.lon);
  confere ("exp+distância ida e volta", d_volta.distancia, 360.623881, 1e-6);
  g_meio = geometria365 ("geodesica", 1, 0, 0, 0, 90, 0.5);
  confere ("slerp meio: lon=45", g_meio.lon, 45, 1e-9);
  confere ("slerp meio: lat=0", g_meio.lat, 0, 1e-9);
  confere ("slerp meio: distância parcial=pi/4", ...
           g_meio.distancia_parcial, pi / 4, 1e-12);
  g0 = geometria365 ("geodesica", 1, 10, 20, -30, 80, 0);
  confere ("slerp t=0 é a origem (lat)", g0.lat, 10, 1e-9);
  g1 = geometria365 ("geodesica", 1, 10, 20, -30, 80, 1);
  confere ("slerp t=1 é o destino (lon)", g1.lon, 80, 1e-9);

  % --- Triângulo esférico (Girard) ---
  tri = geometria365 ("triangulo", 1, 90, 90, 90);
  confere ("triângulo 90+90+90 excesso=90", tri.excesso_graus, 90, tol);
  confere ("triângulo octante área=pi/2", tri.area, pi / 2, 1e-12);
  confere ("triângulo octante é 1/8 da esfera", tri.fracao_da_esfera, ...
           0.125, 1e-12);
  confere ("holonomia = excesso", tri.holonomia_graus, 90, tol);
  confere ("triângulo R=2 área=2pi", ...
           geometria365 ("triangulo", 2, 90, 90, 90).area, 2 * pi, 1e-12);

  % --- Formatação ---
  confere_texto ("formato br", formatacao365 ("br", 0.25), "0,250000");
  confere_texto ("formato br negativo", formatacao365 ("br", -0.5), "-0,500000");
  confere_texto ("formato br sem -0", formatacao365 ("br", -1e-12), "0,000000");
  confere_texto ("formato json", formatacao365 ("json", 0.25), "0.250000");
  confere_texto ("formato json sem -0", ...
                 formatacao365 ("json", -1e-12), "0.000000");

  total = ARA365_TOTAL;
  falhas = ARA365_FALHAS;
  printf ("%d/%d testes passaram\n", total - falhas, total);
endfunction

function confere (nome, obtido, esperado, tol)
  global ARA365_TOTAL ARA365_FALHAS;
  ARA365_TOTAL += 1;
  if (! isscalar (obtido) || abs (obtido - esperado) > tol)
    ARA365_FALHAS += 1;
    printf ("FALHOU: %s (obtido=%.12g esperado=%.12g)\n", ...
            nome, obtido, esperado);
  endif
endfunction

function confere_texto (nome, obtido, esperado)
  global ARA365_TOTAL ARA365_FALHAS;
  ARA365_TOTAL += 1;
  if (! strcmp (obtido, esperado))
    ARA365_FALHAS += 1;
    printf ("FALHOU: %s (obtido=%s esperado=%s)\n", nome, obtido, esperado);
  endif
endfunction
