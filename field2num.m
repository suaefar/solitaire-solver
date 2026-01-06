function n = field2num(f)
  idx = [3:5 10:12 15:21 22:28 29:35 38:40 45:47];
  n = 2.^(32:-1:0)*(f(idx)==1)(:);
endfunction
