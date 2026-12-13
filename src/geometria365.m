% ARA 365 -- Geometria riemanniana em Octave.
% Linguagem principal: Octave.
% Nucleo matematico: metrica, simbolos de Christoffel, curvatura
% gaussiana/seccional, curvatura de Ricci escalar, geodesicas na
% esfera, mapa exponencial, circulos geodesicos e Gauss-Bonnet.
% Todas as contas deste projeto vivem aqui (e nos demais .m);
% o Python em src/web.py e apenas um despachante HTTP.

function s = geometria365 (acao, varargin)
  switch (acao)
    case "esfera"
      s = esfera (varargin{1}, varargin{2});
    case "toro"
      s = toro (varargin{1}, varargin{2}, varargin{3});
    case "catenoide"
      s = catenoide (varargin{1});
    case "paraboloide"
      s = paraboloide (varargin{1});
    case "hiperbolico"
      s = circulo_geodesico ("hiperbolico", varargin{1});
    case "circulo"
      s = circulo_geodesico (varargin{1}, varargin{2});
    case "distancia"
      s = distancia (varargin{1}, varargin{2}, varargin{3}, ...
                     varargin{4}, varargin{5});
    case "exponencial"
      s = exponencial (varargin{1}, varargin{2}, varargin{3}, ...
                       varargin{4}, varargin{5});
    case "geodesica"
      s = geodesica (varargin{1}, varargin{2}, varargin{3}, ...
                     varargin{4}, varargin{5}, varargin{6});
    case "triangulo"
      s = triangulo (varargin{1}, varargin{2}, varargin{3}, varargin{4});
    case "gauss-bonnet"
      s = gauss_bonnet (varargin{1});
    otherwise
      error ("ação desconhecida no núcleo: %s", acao);
  endswitch
endfunction

% ------------------------------------------------------------------
% Esfera de raio R, coordenadas (theta, phi): theta e a colatitude.
% Metrica: ds^2 = R^2 dtheta^2 + R^2 sin^2(theta) dphi^2.
% Christoffel nao nulos:
%   Gamma^theta_{phi phi}   = -sin(theta) cos(theta)
%   Gamma^phi_{theta phi}   = cot(theta)   (e o simetrico em theta/phi)
% Curvatura gaussiana (e seccional, em dimensao 2) K = 1/R^2,
% curvaturas principais k1 = k2 = 1/R, Ricci escalar = 2K.
function s = esfera (R, theta_graus)
  exige_positivo ("R", R);
  exige_faixa ("theta", theta_graus, 0, 180);
  theta = theta_graus * pi / 180;
  s = struct ();
  s.superficie = "esfera";
  s.R = R;
  s.theta_graus = theta_graus;
  s.E = R ^ 2;
  s.F = 0;
  s.G = R ^ 2 * sin (theta) ^ 2;
  s.det_g = s.E * s.G - s.F ^ 2;
  s.sqrt_det_g = sqrt (s.det_g);
  s.K = 1 / R ^ 2;
  s.seccional = s.K;
  s.ricci_escalar = 2 * s.K;
  s.k1 = 1 / R;
  s.k2 = 1 / R;
  s.H = (s.k1 + s.k2) / 2;
  s.christ_theta_phiphi = -sin (theta) * cos (theta);
  if (theta_graus == 0 || theta_graus == 180)
    % Nos polos a carta (theta, phi) degenera: cot(theta) explode.
    s.christ_phi_thetaphi = Inf;
  else
    s.christ_phi_thetaphi = cos (theta) / sin (theta);
  endif
  s.area = 4 * pi * R ^ 2;
  s.circunferencia = 2 * pi * R;
  s.gauss_bonnet = integral_esfera (R);
  s.euler = 2;
endfunction

% Integral de K dA na esfera por Simpson composto em theta:
% int_0^pi (1/R^2) * R^2 sin(theta) dtheta * int_0^{2pi} dphi = 4 pi.
function v = integral_esfera (R)
  n = 720;
  h = pi / n;
  soma = 0;
  for i = 0:n
    theta = i * h;
    peso = peso_simpson (i, n);
    soma += peso * (1 / R ^ 2) * R ^ 2 * sin (theta);
  endfor
  v = 2 * pi * soma * h / 3;
endfunction

% ------------------------------------------------------------------
% Toro de revolucao: raio maior R, raio menor r, angulo theta no
% tubo (theta = 0 no equador externo, theta = 180 no interno).
% Metrica: ds^2 = r^2 dtheta^2 + (R + r cos theta)^2 dphi^2.
%   k1 = 1/r,  k2 = cos(theta)/(R + r cos theta),  K = k1 k2.
% K > 0 fora, K = 0 em cima/embaixo, K < 0 na parte interna;
% a integral total e zero (Gauss-Bonnet, chi = 0).
% Christoffel:
%   Gamma^theta_{phi phi} = (R + r cos theta) sin theta / r
%   Gamma^phi_{theta phi} = -r sin theta / (R + r cos theta)
function s = toro (R, r, theta_graus)
  exige_positivo ("R", R);
  exige_positivo ("r", r);
  if (r >= R)
    error ("no toro é preciso r < R (recebido R=%g, r=%g)", R, r);
  endif
  exige_faixa ("theta", theta_graus, 0, 360);
  theta = theta_graus * pi / 180;
  s = struct ();
  s.superficie = "toro";
  s.R = R;
  s.r = r;
  s.theta_graus = theta_graus;
  s.E = r ^ 2;
  s.F = 0;
  s.G = (R + r * cos (theta)) ^ 2;
  s.det_g = s.E * s.G;
  s.sqrt_det_g = sqrt (s.det_g);
  s.k1 = 1 / r;
  s.k2 = cos (theta) / (R + r * cos (theta));
  s.K = s.k1 * s.k2;
  s.seccional = s.K;
  s.ricci_escalar = 2 * s.K;
  s.H = (s.k1 + s.k2) / 2;
  s.christ_theta_phiphi = (R + r * cos (theta)) * sin (theta) / r;
  s.christ_phi_thetaphi = -r * sin (theta) / (R + r * cos (theta));
  s.area = 4 * pi ^ 2 * R * r;
  s.gauss_bonnet = integral_toro (R, r);
  s.euler = 0;
endfunction

% Integral de K dA no toro por Simpson: o integrando em theta e
% K * r (R + r cos theta) = cos theta, cuja integral em [0, 2pi] e 0.
function v = integral_toro (R, r)
  n = 720;
  h = 2 * pi / n;
  soma = 0;
  for i = 0:n
    theta = i * h;
    K = cos (theta) / (r * (R + r * cos (theta)));
    soma += peso_simpson (i, n) * K * r * (R + r * cos (theta));
  endfor
  v = 2 * pi * soma * h / 3;
endfunction

% ------------------------------------------------------------------
% Catenoide (cosh u cos v, cosh u sin v, u): superficie minima,
% H = 0, curvaturas principais +-sech^2(u), K = -sech^4(u) < 0.
function s = catenoide (u)
  exige_faixa ("u", u, -10, 10);
  s = struct ();
  s.superficie = "catenoide";
  s.u = u;
  s.E = cosh (u) ^ 2;
  s.F = 0;
  s.G = cosh (u) ^ 2;
  s.det_g = s.E * s.G;
  s.sqrt_det_g = sqrt (s.det_g);
  s.k1 = 1 / cosh (u) ^ 2;
  s.k2 = -s.k1;
  s.K = -1 / cosh (u) ^ 4;
  s.seccional = s.K;
  s.ricci_escalar = 2 * s.K;
  s.H = 0;
  s.euler = 0;
endfunction

% ------------------------------------------------------------------
% Paraboloide z = (x^2 + y^2)/2 a distancia radial r do vertice:
% K = 1/(1 + r^2)^2 (vale 1 no vertice e decai para 0).
function s = paraboloide (r)
  exige_faixa ("r", r, 0, 1000);
  s = struct ();
  s.superficie = "paraboloide";
  s.r = r;
  s.K = 1 / (1 + r ^ 2) ^ 2;
  s.seccional = s.K;
  s.ricci_escalar = 2 * s.K;
  s.k1 = 1 / (1 + r ^ 2) ^ (3 / 2);
  s.k2 = 1 / sqrt (1 + r ^ 2);
  s.H = (s.k1 + s.k2) / 2;
endfunction

% ------------------------------------------------------------------
% Circulo geodesico de raio rho nos tres modelos de curvatura
% constante: esfera (K = +1), plano (K = 0) e plano hiperbolico
% (K = -1, o mesmo K da pseudoesfera). Comprimento e area do disco:
%   esfera:      C = 2 pi sin rho,   A = 2 pi (1 - cos rho)
%   plano:       C = 2 pi rho,       A = pi rho^2
%   hiperbolico: C = 2 pi sinh rho,  A = 2 pi (cosh rho - 1)
% O campo de Jacobi ao longo da geodesica radial e sin/s/rho/sinh.
function s = circulo_geodesico (modelo, rho)
  exige_faixa ("rho", rho, 0, 20);
  s = struct ();
  s.modelo = modelo;
  s.rho = rho;
  switch (modelo)
    case "esfera"
      if (rho > pi)
        error ("na esfera unitaria, rho deve ser <= pi");
      endif
      s.K = 1;
      s.comprimento = 2 * pi * sin (rho);
      s.area_disco = 2 * pi * (1 - cos (rho));
      s.jacobi = sin (rho);
    case "plano"
      s.K = 0;
      s.comprimento = 2 * pi * rho;
      s.area_disco = pi * rho ^ 2;
      s.jacobi = rho;
    case "hiperbolico"
      s.K = -1;
      s.comprimento = 2 * pi * sinh (rho);
      s.area_disco = 2 * pi * (cosh (rho) - 1);
      s.jacobi = sinh (rho);
    otherwise
      error ("modelo desconhecido: %s (use esfera, plano ou hiperbolico)", ...
             modelo);
  endswitch
  s.seccional = s.K;
  s.ricci_escalar = 2 * s.K;
  s.comprimento_euclidiano = 2 * pi * rho;
endfunction

% ------------------------------------------------------------------
% Distancia geodesica (circulo maximo) entre dois pontos dados por
% latitude/longitude em graus, numa esfera de raio R. Devolve tambem
% o angulo central e o rumo inicial (azimute, 0 = norte, 90 = leste),
% a conta classica de navegacao em carta nautica.
function s = distancia (R, lat1, lon1, lat2, lon2)
  exige_positivo ("R", R);
  exige_lat_lon (lat1, lon1);
  exige_lat_lon (lat2, lon2);
  p1 = lat1 * pi / 180;
  p2 = lat2 * pi / 180;
  dl = (lon2 - lon1) * pi / 180;
  % Formula de haversine: estavel para distancias curtas.
  a = sin ((p2 - p1) / 2) ^ 2 + cos (p1) * cos (p2) * sin (dl / 2) ^ 2;
  a = min (max (a, 0), 1);
  angulo = 2 * asin (sqrt (a));
  s = struct ();
  s.R = R;
  s.angulo_central_rad = angulo;
  s.angulo_central_graus = angulo * 180 / pi;
  s.distancia = R * angulo;
  y = sin (dl) * cos (p2);
  x = cos (p1) * sin (p2) - sin (p1) * cos (p2) * cos (dl);
  rumo = atan2 (y, x) * 180 / pi;
  if (rumo < 0)
    rumo += 360;
  endif
  s.rumo_inicial_graus = rumo;
endfunction

% ------------------------------------------------------------------
% Mapa exponencial na esfera: partindo de (lat, lon), seguindo o
% rumo (graus, 0 = norte) por uma distancia geodesica dada, onde
% se chega? E o exp_p(v) com |v| = distancia na direcao do rumo.
function s = exponencial (R, lat, lon, rumo_graus, dist)
  exige_positivo ("R", R);
  exige_lat_lon (lat, lon);
  exige_faixa ("rumo", rumo_graus, 0, 360);
  exige_faixa ("distancia", dist, 0, 1e9);
  delta = dist / R;
  p1 = lat * pi / 180;
  l1 = lon * pi / 180;
  rumo = rumo_graus * pi / 180;
  sin_p2 = sin (p1) * cos (delta) + cos (p1) * sin (delta) * cos (rumo);
  p2 = asin (min (max (sin_p2, -1), 1));
  l2 = l1 + atan2 (sin (rumo) * sin (delta) * cos (p1), ...
                   cos (delta) - sin (p1) * sin (p2));
  s = struct ();
  s.R = R;
  s.lat = p2 * 180 / pi;
  s.lon = normaliza_lon (l2 * 180 / pi);
  s.delta_rad = delta;
  s.delta_graus = delta * 180 / pi;
endfunction

% ------------------------------------------------------------------
% Ponto a fracao t da geodesica (slerp) entre dois pontos da esfera.
function s = geodesica (R, lat1, lon1, lat2, lon2, t)
  exige_faixa ("t", t, 0, 1);
  d = distancia (R, lat1, lon1, lat2, lon2);
  omega = d.angulo_central_rad;
  v1 = latlon_para_vetor (lat1, lon1);
  v2 = latlon_para_vetor (lat2, lon2);
  if (omega < 1e-12)
    v = v1;
  else
    v = (sin ((1 - t) * omega) * v1 + sin (t * omega) * v2) / sin (omega);
  endif
  s = struct ();
  s.R = R;
  s.t = t;
  s.lat = asin (min (max (v(3), -1), 1)) * 180 / pi;
  s.lon = normaliza_lon (atan2 (v(2), v(1)) * 180 / pi);
  s.distancia_total = d.distancia;
  s.distancia_parcial = t * d.distancia;
  s.rumo_inicial_graus = d.rumo_inicial_graus;
endfunction

function v = latlon_para_vetor (lat, lon)
  p = lat * pi / 180;
  l = lon * pi / 180;
  v = [cos(p)*cos(l); cos(p)*sin(l); sin(p)];
endfunction

function lon = normaliza_lon (lon)
  while (lon > 180)
    lon -= 360;
  endwhile
  while (lon <= -180)
    lon += 360;
  endwhile
endfunction

% ------------------------------------------------------------------
% Triangulo esférico de angulos A, B, C (graus) na esfera de raio R:
% excesso E = A + B + C - pi e area = R^2 E (Girard). O excesso e
% tambem a holonomia do transporte paralelo ao redor do triangulo.
function s = triangulo (R, A, B, C)
  exige_positivo ("R", R);
  exige_faixa ("A", A, 0, 180);
  exige_faixa ("B", B, 0, 180);
  exige_faixa ("C", C, 0, 180);
  excesso_graus = A + B + C - 180;
  if (excesso_graus <= 0)
    error ("num triangulo esférico, A+B+C deve passar de 180 graus");
  endif
  s = struct ();
  s.R = R;
  s.excesso_graus = excesso_graus;
  s.excesso_rad = excesso_graus * pi / 180;
  s.area = R ^ 2 * s.excesso_rad;
  s.holonomia_graus = excesso_graus;
  s.area_esfera = 4 * pi * R ^ 2;
  s.fracao_da_esfera = s.area / s.area_esfera;
endfunction

% ------------------------------------------------------------------
% Gauss-Bonnet: integral de K dA = 2 pi chi, conferida por integracao
% numerica (Simpson) na esfera e no toro.
function s = gauss_bonnet (nome)
  s = struct ();
  s.superficie = nome;
  switch (nome)
    case "esfera"
      s.euler = 2;
      s.integral = integral_esfera (1);
    case "toro"
      s.euler = 0;
      s.integral = integral_toro (3, 1);
    otherwise
      error ("gauss-bonnet: use esfera ou toro (recebido: %s)", nome);
  endswitch
  s.dois_pi_chi = 2 * pi * s.euler;
  s.erro = abs (s.integral - s.dois_pi_chi);
endfunction

% ------------------------------------------------------------------
function p = peso_simpson (i, n)
  if (i == 0 || i == n)
    p = 1;
  elseif (mod (i, 2) == 1)
    p = 4;
  else
    p = 2;
  endif
endfunction

function exige_positivo (nome, x)
  if (! isscalar (x) || ! isfinite (x) || x <= 0)
    error ("%s deve ser positivo (recebido: %g)", nome, x);
  endif
endfunction

function exige_faixa (nome, x, minimo, maximo)
  if (! isscalar (x) || ! isfinite (x) || x < minimo || x > maximo)
    error ("%s fora do intervalo [%g, %g] (recebido: %g)", ...
           nome, minimo, maximo, x);
  endif
endfunction

function exige_lat_lon (lat, lon)
  exige_faixa ("latitude", lat, -90, 90);
  exige_faixa ("longitude", lon, -180, 180);
endfunction
