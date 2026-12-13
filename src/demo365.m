% ARA 365 -- demonstração determinística (saida fixa, sem relogio
% nem aleatoriedade): um roteiro de carta nautica pela curvatura.
% Linguagem principal: Octave.

function demo365 ()
  br = @(x) formatacao365 ("br", x);
  br2 = @(x) formatacao365 ("br2", x);

  printf ("ARA 365 - Geometria riemanniana em Octave\n");
  printf ("A curvatura manda no caminho\n");
  printf ("\n== A esfera: curvatura constante positiva ==\n");
  e1 = geometria365 ("esfera", 1, 60);
  e2 = geometria365 ("esfera", 2, 60);
  printf ("esfera R=1: K = %s (= 1/R^2), Ricci escalar = %s\n", ...
          br (e1.K), br (e1.ricci_escalar));
  printf ("esfera R=2: K = %s, área = %s, circunferência = %s\n", ...
          br (e2.K), br (e2.area), br (e2.circunferencia));
  printf ("métrica em theta=60 graus (R=2): ds^2 = %s dtheta^2 + %s dphi^2\n", ...
          br (e2.E), br (e2.G));
  printf ("Christoffel (theta=60): Gamma^theta_phiphi = %s, Gamma^phi_thetaphi = %s\n", ...
          br (e2.christ_theta_phiphi), br (e2.christ_phi_thetaphi));

  printf ("\n== O toro: a curvatura muda de sinal ==\n");
  for theta = [0, 90, 180]
    t = geometria365 ("toro", 3, 1, theta);
    printf ("toro R=3, r=1, theta=%3d graus: K = %s (k1=%s, k2=%s)\n", ...
            theta, br (t.K), br (t.k1), br (t.k2));
  endfor
  gb_toro = geometria365 ("gauss-bonnet", "toro");
  printf ("integral de K no toro = %s (Gauss-Bonnet: 2*pi*chi, chi=0)\n", ...
          br (gb_toro.integral));

  printf ("\n== Superfícies de curvatura negativa ==\n");
  for u = [0, 1, 2]
    c = geometria365 ("catenoide", u);
    printf ("catenoide u=%d: K = %s, H = %s (superfície mínima)\n", ...
            u, br (c.K), br (c.H));
  endfor
  h = geometria365 ("hiperbolico", 1);
  printf ("plano hiperbólico: K = %s em toda parte (como a pseudoesfera)\n", ...
          br (h.K));
  printf ("círculo geodésico de raio 1: esfera %s < plano %s < hiperbólico %s\n", ...
          br (geometria365 ("circulo", "esfera", 1).comprimento), ...
          br (geometria365 ("circulo", "plano", 1).comprimento), ...
          br (h.comprimento));

  printf ("\n== Geodésicas: o caminho mais curto na carta ==\n");
  rota = geometria365 ("distancia", 6371, -23.55, -46.63, -22.91, -43.17);
  printf ("São Paulo -> Rio (R=6371 km): %s km, rumo inicial %s graus\n", ...
          br2 (rota.distancia), br2 (rota.rumo_inicial_graus));
  meio = geometria365 ("geodesica", 1, 0, 0, 0, 90, 0.5);
  printf ("meio da geodésica (0,0)->(0,90) na esfera unitária: lat %s, lon %s\n", ...
          br (meio.lat), br (meio.lon));
  destino = geometria365 ("exponencial", 1, 0, 0, 90, pi / 3);
  printf ("mapa exp: rumo 90 graus por pi/3 a partir de (0,0): lat %s, lon %s\n", ...
          br (destino.lat), br (destino.lon));
  destino_n = geometria365 ("exponencial", 1, 0, 0, 0, pi / 6);
  printf ("mapa exp: rumo 0 (norte) por pi/6 a partir de (0,0): lat %s, lon %s\n", ...
          br (destino_n.lat), br (destino_n.lon));

  printf ("\n== Triângulos e Gauss-Bonnet ==\n");
  tri = geometria365 ("triangulo", 1, 90, 90, 90);
  printf ("triângulo esférico 90+90+90: excesso %s graus, área %s (= pi/2)\n", ...
          br (tri.excesso_graus), br (tri.area));
  gb = geometria365 ("gauss-bonnet", "esfera");
  printf ("Gauss-Bonnet, esfera: integral de K dA = %s (= 4*pi), erro %s\n", ...
          br (gb.integral), br (gb.erro));
  p = geometria365 ("paraboloide", 1);
  printf ("paraboloide z=(x^2+y^2)/2 em r=1: K = %s (no vértice, K=1)\n", ...
          br (p.K));
  printf ("\nFim da travessia: quem manda no caminho é a curvatura.\n");
endfunction
