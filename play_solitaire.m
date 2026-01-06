#!/usr/bin/env octave
close all
clear
clc

pkg load parallel communications;

% initialize field
field = zeros(7,7,'single');
field(3:5,:) = 1;
field(:,3:5) = 1;
field(4,4) = -1;

% define start field
n0 = field2num(field);

% width of search window
max_width = 10000;
data_file = sprintf('P_%.0f.dat',max_width);

if exist(data_file,'file')
  load(data_file);
else
  P = cell(32,1);
  P{1} = [0 n0];
  for i=2:32
    P_now = P{i-1};
    if ~isempty(P_now)
      printf('# new options = %.0f\n',size(P_now,1));
      [~, unique_idx, ~] = unique(P_now(:,2),'stable');
      printf('# unique new options = %.0f\n',numel(unique_idx));

      N_now = num2cell(P_now(unique_idx(1:min(end,max_width)),2));
      N_next = parcellfun(nproc('all'),@step,N_now,'UniformOutput',0,'ChunksPerProc',100,'VerboseLevel',1);
      P_next = cellfun(@(p,n) [p+zeros(size(n)),n], N_now, N_next,'UniformOutput',0);

      [~, sort_idx] = sort(cellfun(@(x) size(x,1) ,P_next),'descend');
      P_next = vertcat(P_next{sort_idx});

      P{i} = P_next;
    endif
    printf('%.0f\n',cellfun(@(x) size(x,1),P));
  endfor
  save('-binary',data_file,'P');
endif

function plot_solution(fields, filename)
  h = figure('Position',[0 0 400 400],'visible','off');
  colormap('viridis');
  data = [];
  for i=1:6
    data_row = [];
    for j=1:6
      idx = j+(i-1).*6;
      if idx <= numel(fields)
        if idx > 1
          added = fields{idx} > fields{idx-1};
          removed = fields{idx} < fields{idx-1};
          data_row = [data_row, fields{idx}+0.5.*(added-removed)];
        else
          data_row = [data_row, fields{idx}];
        endif
      else
        data_row = [data_row, num2field(0)];
      endif
      data_row = [data_row, nan(size(data_row,1),1)];
    endfor
    data = [data;data_row];
    data = [data; nan(1,size(data,2))];
  endfor
  data = [nan(1,size(data,2));data];
  data = [nan(size(data,1),1),data];
  imagesc(data);
  axis image;
  grid off;
  xticks([]);
  yticks([]);
  print('-dpng',filename);
  close(h);
endfunction

function recursive_backtrace(P, d, p, max_diversions)
  idx = find(P{d}(:,2)==p(d));
  nodes = P{d}(idx,1);
  [~, rand_idx] = sort(rand(size(nodes)));
  nodes = nodes(rand_idx(1:min(end,max_diversions)));
  d -= 1;
  for i=1:numel(nodes)
    p(d) = nodes(i);
    if d > 1
      recursive_backtrace(P, d, p, max_diversions);
    else
      solution = sprintf('%010.0f_',p)(1:end-1);
      solution_hash = hash('sha256',solution)(1:16);
      printf('[%s] %s\n',solution_hash,solution);
      fields = cellfun(@num2field,num2cell(p),'UniformOutput',0);
      plot_solution(fields, ['solutions' filesep solution_hash '.png']);
    endif
  endfor
endfunction

% start point for backtrace
d = numel(P);
p = zeros(d,1);
p(d) = 65536;

% find and print 1000 random solutions
mkdir('solutions');
for i=1:1000
  recursive_backtrace(P, d, p, 1);
end

%% print all found solutions
%recursive_backtrace(P, d, p, inf);
