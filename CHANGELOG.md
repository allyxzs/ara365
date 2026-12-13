# Changelog

## 1.0.0 — 2026-12-13

- Lançamento inicial do ARA 365: geometria riemanniana em Octave,
  "A curvatura manda no caminho", com identidade de carta náutica
  antiga (azul-marinho, rosa dos ventos, linhas de rumo e sondagens).
- Núcleo Octave (`src/geometria365.m`): métrica, símbolos de
  Christoffel, curvatura gaussiana/seccional, Ricci escalar,
  curvaturas principais de esfera, toro, catenoide e paraboloide,
  plano hiperbólico (K = −1), círculos geodésicos nos três modelos
  de curvatura constante, distância geodésica com rumo inicial,
  geodésica por slerp, mapa exponencial na esfera, triângulo
  esférico (Girard/holonomia) e Gauss–Bonnet por integração
  numérica (Simpson).
- CLI com comandos, demo determinística, suíte de testes própria e
  servidor local somente em 127.0.0.1, porta 3650, com API JSON;
  página HTML e `grafico.svg` gerados pelo próprio núcleo Octave
  (Python é só o despachante HTTP, pois o Octave não traz servidor).
- README detalhado com logo, GIF no topo, print e gráfico.
