% ARA 365 -- formatacao de numeros (pt-BR na tela, ponto no JSON).
% Linguagem principal: Octave.

function txt = formatacao365 (modo, x)
  switch (modo)
    case "br"
      txt = numero_br (x, 6);
    case "br4"
      txt = numero_br (x, 4);
    case "br2"
      txt = numero_br (x, 2);
    case "json"
      txt = numero_json (x);
    otherwise
      error ("modo de formatacao desconhecido: %s", modo);
  endswitch
endfunction

function txt = numero_br (x, casas)
  if (isinf (x))
    if (x > 0)
      txt = "infinito";
    else
      txt = "-infinito";
    endif
    return;
  endif
  txt = sprintf ("%.*f", casas, x);
  % Evita "-0,000000" vindo de arredondamento de valores ~0.
  if (str2double (txt) == 0)
    txt = sprintf ("%.*f", casas, 0);
  endif
  txt = strrep (txt, ".", ",");
endfunction

function txt = numero_json (x)
  if (! isfinite (x))
    txt = "null";
    return;
  endif
  txt = sprintf ("%.6f", x);
  if (str2double (txt) == 0)
    txt = "0.000000";
  endif
endfunction
