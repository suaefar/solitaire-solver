function f = num2field(n)
  v = de2bi(round(n),'left-msb');
  v = [zeros(1,33-numel(v)), v];
  idx = [3:5 10:12 15:21 22:28 29:35 38:40 45:47];
  f = zeros(7,7,'single');
  f(idx) = single(v(:).*2-1);
endfunction
