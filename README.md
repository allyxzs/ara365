# ARA 365 — Geometria riemanniana em Octave

![logo](assets/logo.svg)

![demo](assets/demo.gif)

> **"A curvatura manda no caminho."**

Agente especializado em geometria riemanniana, da família ARA (de
allyxzs), escrito em **Octave**. A identidade visual é a de uma carta
náutica antiga: azul-marinho sobre pergaminho, rosa dos ventos,
linhas de rumo e sondagens — só que as sondagens, aqui, medem
curvatura. O núcleo matemático é 100% Octave: métrica, símbolos de
Christoffel, curvatura gaussiana/seccional, Ricci escalar,
geodésicas, mapa exponencial e Gauss–Bonnet. Python aparece só no
despachante web (o Octave não traz servidor HTTP) e no gerador de
GIF/PNG — nenhuma conta vive nele.

![print](assets/print.png)

![gráfico](assets/grafico.svg)

## O que ele calcula

| caso | resultado | como |
|---|---|---|
| esfera R=1 | K = 1,000000; Ricci escalar = 2,000000 | K = 1/R², Ricci = 2K |
| esfera R=2, θ=60° | métrica ds² = 4 dθ² + 3 dφ²; K = 0,250000 | carta (θ, φ), θ = colatitude |
| Christoffel da esfera em θ=60° | Γ^θ_φφ = −0,433013; Γ^φ_θφ = 0,577350 | −sen θ cos θ; cot θ |
| toro R=3, r=1, θ=0° (fora) | K = +0,250000 | k₁k₂, k₁=1/r |
| toro R=3, r=1, θ=90° | K = 0,000000 | k₂ = 0 no topo |
| toro R=3, r=1, θ=180° (dentro) | K = −0,500000; Ricci escalar = −1,000000 | sela no equador interno |
| integral de K no toro | 0,000000 | Gauss–Bonnet, χ = 0 (Simpson) |
| catenoide u=0 / u=1 | K = −1,000000 / −0,176378; H = 0 | K = −sech⁴(u), superfície mínima |
| plano hiperbólico (pseudoesfera) | K = −1,000000 em toda parte | curvatura constante negativa |
| círculo geodésico de raio 1 | esfera 5,287118 < plano 6,283185 < hiperbólico 7,384007 | 2π sen ρ; 2πρ; 2π senh ρ |
| São Paulo → Rio (R=6371 km) | 360,62 km; rumo inicial 79,30° | haversine + azimute |
| mapa exponencial: rumo 90° por π/3 de (0,0) | lat 0,000000; lon 60,000000 | exp_p(v) na esfera unitária |
| triângulo esférico 90°+90°+90° | excesso 90°; área 1,570796 (= π/2) | Girard; 1/8 da esfera |
| Gauss–Bonnet na esfera | ∫K dA = 12,566371 (= 4π) | integração numérica (Simpson) |
| paraboloide z=(x²+y²)/2 em r=1 | K = 0,250000 (no vértice, K=1) | K = 1/(1+r²)² |

Também: curvaturas principais e curvatura média H de esfera, toro,
catenoide e paraboloide; área do disco geodésico e campo de Jacobi
(sen ρ / ρ / senh ρ) nos três modelos de curvatura constante;
geodésica por interpolação esférica (slerp) entre dois pontos;
holonomia do transporte paralelo ao redor de um triângulo esférico
(igual ao excesso angular).

## Como rodar

Requer o Octave (`octave-cli`):

```sh
sudo apt-get install -y octave
./bin/ara365 --version   # ARA 365 1.0.0
./bin/ara365 demo
```

O lançador procura o `octave-cli` em `$OCTAVE`, em `~/octave-ara365`
(toolchain extraída localmente, sem instalação global) ou no `PATH`,
e roda o núcleo com `--no-gui --no-init-file --no-site-file`, para a
saída ser determinística.

Comandos:

```sh
./bin/ara365 esfera 2 60                              # métrica, K, Christoffel
./bin/ara365 toro 3 1 180                             # K muda de sinal no toro
./bin/ara365 catenoide 1                              # K=-sech^4(u), H=0
./bin/ara365 paraboloide 1                            # K=1/(1+r^2)^2
./bin/ara365 hiperbolico 1                            # círculo geodésico, K=-1
./bin/ara365 circulo esfera 1                         # esfera|plano|hiperbolico
./bin/ara365 distancia 6371 -23.55 -46.63 -22.91 -43.17   # São Paulo -> Rio
./bin/ara365 geodesica 1 0 0 0 90 0.5                 # meio da rota (slerp)
./bin/ara365 exponencial 1 0 0 90 1.047198            # mapa exponencial
./bin/ara365 triangulo 1 90 90 90                     # excesso e área (Girard)
./bin/ara365 gauss-bonnet esfera                      # integral de K dA = 4pi
./bin/ara365 gauss-bonnet toro                        # integral de K dA = 0
./bin/ara365 grafico                                  # imprime o grafico.svg
./bin/ara365 pagina                                   # imprime a página HTML
./bin/ara365 serve                                    # http://127.0.0.1:3650/
```

Saída real de `./bin/ara365 esfera 2 60`:

```text
Esfera de raio R=2,000000, colatitude theta=60,000000 graus
métrica: ds^2 = 4,000000 dtheta^2 + 3,000000 dphi^2 (F=0,000000)
det g = 12,000000, sqrt(det g) = 3,464102
curvatura gaussiana K = 0,250000 (= 1/R^2)
curvatura seccional = 0,250000, Ricci escalar = 0,500000 (= 2K)
curvaturas principais k1 = k2 = 0,500000, H = 0,500000
Christoffel: Gamma^theta_phiphi = -0,433013
Christoffel: Gamma^phi_thetaphi = 0,577350
área = 50,265482, circunferência = 12,566371
Gauss-Bonnet: integral de K dA = 12,566371 (= 4*pi)
```

Saída real de `./bin/ara365 distancia 6371 -23.55 -46.63 -22.91 -43.17`:

```text
Distância geodésica (esfera R=6371,000000): 360,623881
ângulo central = 3,243168 graus (0,056604 rad)
rumo inicial = 79,304987 graus (0=norte, 90=leste)
```

E de `./bin/ara365 demo` (determinística, roteiro de travessia):

```text
ARA 365 - Geometria riemanniana em Octave
A curvatura manda no caminho

== A esfera: curvatura constante positiva ==
esfera R=1: K = 1,000000 (= 1/R^2), Ricci escalar = 2,000000
esfera R=2: K = 0,250000, área = 50,265482, circunferência = 12,566371
métrica em theta=60 graus (R=2): ds^2 = 4,000000 dtheta^2 + 3,000000 dphi^2
Christoffel (theta=60): Gamma^theta_phiphi = -0,433013, Gamma^phi_thetaphi = 0,577350

== O toro: a curvatura muda de sinal ==
toro R=3, r=1, theta=  0 graus: K = 0,250000 (k1=1,000000, k2=0,250000)
toro R=3, r=1, theta= 90 graus: K = 0,000000 (k1=1,000000, k2=0,000000)
toro R=3, r=1, theta=180 graus: K = -0,500000 (k1=1,000000, k2=-0,500000)
integral de K no toro = 0,000000 (Gauss-Bonnet: 2*pi*chi, chi=0)
...
São Paulo -> Rio (R=6371 km): 360,62 km, rumo inicial 79,30 graus
...
Gauss-Bonnet, esfera: integral de K dA = 12,566371 (= 4*pi), erro 0,000000
```

## Servidor web e API

`./bin/ara365 serve` sobe um servidor **somente em 127.0.0.1**,
porta **3650** (outra porta: `./bin/ara365 serve --port 3650`). A
página, no feitio de carta náutica antiga, e todas as respostas são
geradas pelo núcleo Octave; o despachante Python (`src/web.py`) só
valida parâmetros e entrega o resultado, porque o Octave não traz
servidor HTTP.

| rota | parâmetros | resposta |
|---|---|---|
| `GET /` | — | página HTML (carta náutica, com formulários) |
| `GET /api/grafico.svg` | — | gráfico de sondagens (SVG do núcleo) |
| `GET /api/esfera` | `R`, `theta` (graus) | métrica, K, Ricci, Christoffel, área |
| `GET /api/toro` | `R`, `r`, `theta` (graus) | idem, para o toro (exige r < R) |
| `GET /api/distancia` | `R`, `lat1`, `lon1`, `lat2`, `lon2` | distância, ângulo central, rumo |
| `GET /api/exponencial` | `R`, `lat`, `lon`, `rumo`, `distancia` | destino lat/lon |

Parâmetro fora do intervalo responde `400` em JSON, rota
desconhecida responde `404` e método diferente de GET responde
`405`. Exemplo real:

```sh
curl 'http://127.0.0.1:3650/api/toro?R=3&r=1&theta=180'
# {"superficie":"toro","R":3.000000,"r":1.000000,"theta_graus":180.000000,"E":1.000000,"G":4.000000,"K":-0.500000,"seccional":-0.500000,"ricci_escalar":-1.000000,"k1":1.000000,"k2":-0.500000,"H":0.250000,"christ_theta_phiphi":0.000000,"christ_phi_thetaphi":0.000000,"area":118.435253,"gauss_bonnet":0.000000}
```

## Testes

```sh
make test
```

A suíte do núcleo (dentro do Octave, `src/testes365.m`) tem **95
verificações** contra âncoras conferidas antes em Python: K da
esfera/toro/catenoide/paraboloide, Christoffel da esfera e do toro,
Gauss–Bonnet numérico (esfera 4π, toro 0), círculos geodésicos nos
três modelos, distância São Paulo–Rio, mapa exponencial (inclusive
cruzando o antimeridiano), slerp, triângulo de Girard e formatação.
`tests/testes.sh` acrescenta 10 verificações de integração (versão,
API JSON, gráfico byte a byte, página). O CI (GitHub Actions,
`ubuntu-24.04`, `apt install octave`) roda os testes, a demo e
confere que `make grafico` reproduz `assets/grafico.svg` byte a byte.

## Estrutura

```text
bin/ara365            lançador (acha o octave-cli; serve via despachante)
src/main365.m         CLI: comandos, ajuda, API JSON
src/geometria365.m    núcleo: métrica, Christoffel, curvatura, geodésicas
src/formatacao365.m   números em pt-BR (tela) e com ponto (JSON)
src/demo365.m         demonstração determinística
src/testes365.m       suíte de testes do núcleo (95 verificações)
src/pagina365.m       página HTML (carta náutica) gerada pelo núcleo
src/grafico365.m      grafico.svg gerado pelo núcleo
src/web.py            despachante HTTP mínimo (só 127.0.0.1)
tests/testes.sh       testes de integração
tools/make_gifs.py    gera demo.gif/print.png da saída real da demo
assets/               logo.svg, grafico.svg, demo.gif, print.png
Makefile              build / test / demo / grafico / serve / clean
```

Os arquivos `.m` levam `linguist-language=Octave` no `.gitattributes`
(a extensão `.m` é ambígua — MATLAB, Objective-C, Mercury — e o
Linguist reconhece "Octave" como linguagem), para a barra de
linguagens do GitHub apontar a linguagem certa.

## Ressalvas honestas

- É geometria de superfícies (dimensão 2): em dimensão 2 a curvatura
  seccional coincide com a gaussiana e o Ricci escalar é 2K; não há
  tensor de Riemann completo em dimensão maior.
- As fórmulas são fechadas para as superfícies listadas (esfera,
  toro de revolução, catenoide, paraboloide, modelos de curvatura
  constante); Gauss–Bonnet é conferido por integração numérica de
  Simpson, não por prova simbólica.
- A Terra é tratada como esfera (haversine): para navegação de
  precisão seria preciso o elipsoide (Vincenty/Karney).
- Nos polos da esfera a carta (θ, φ) degenera: Γ^φ_θφ = cot θ
  diverge, e o programa mostra "infinito" em vez de fingir um número.
- Cada chamada sobe um processo Octave novo (sem daemon): a API
  responde na casa de um segundo por requisição, o que basta para
  uso local.

## Licença

MIT — Copyright (c) 2026 allyxzs. Veja [LICENSE](LICENSE).
