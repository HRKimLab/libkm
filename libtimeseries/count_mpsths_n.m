function [cnt, sCounts] = count_mpsths_n(psths, names)
% COUNT_MPSTHS_N count # of animals, datasets, and trials in multiple psths
%
% [cnt, sCounts] = count_mpsths_n(psths) psths is a struct of psths whose
%   field names are unitkeys (e.g., m27s10r1), as in PLOT_MPSTHS
% [cnt, sCounts] = count_mpsths_n(psths, names) psths is a cell array of
%   psths, and names is a cell array of unitkeys
%
% cnt.n_animal  : # of unique mice. NaN if any name does not have mouse id
% cnt.n_dataset : # of unique mouse + session + run. A name that cannot be
%                 interpreted is counted as its own dataset
% cnt.n_trial   : # of trials that belong to a group. psths from the same
%                 dataset (e.g., neurons) share trials, so each dataset is
%                 counted once using the psth with the most trials
% cnt.n_psth    : # of psths
% sCounts       : e.g., '8 mice, 8 datasets, 991 trials'
%
% Note that if psths were computed from session averages, n_trial is the
% number of sessions.
%
% See also PLOT_MPSTHS

if isstruct(psths)
    names = fieldnames(psths);
    psths = struct2cell(psths);
end
names = names(:);
n_psth = numel(psths);

ukey = NaN(n_psth, 5);
if n_psth > 0
    % names without unitkey (e.g., r1) are allowed. do not show warnings
    ws = warning('off', 'all');
    cleanup = onCleanup(@() warning(ws));
    ukey = str2unitkey5(names);
    clear cleanup
end

cKey = names;
n_trials = zeros(n_psth, 1);
for iP = 1:n_psth
    if all(~isnan(ukey(iP, 1:3))) && all(ukey(iP, 1:2) >= 0)
        cKey{iP} = sprintf('%d_%d_%d', ukey(iP, 1:3));
    end
    % use gnumel, not n_grp. homogenize_psths overwrites n_grp with
    % # of groups when use_subgrp_psths = 1
    n_trials(iP) = nansum(double(psths{iP}.gnumel(:)));
end

[unq_key, ~, iKey] = unique(cKey);
cnt.n_animal = NaN;
if n_psth > 0 && all(ukey(:,1) >= 0)
    cnt.n_animal = numel(unique(ukey(:,1)));
end
cnt.n_dataset = numel(unq_key);
cnt.n_trial = 0;
if n_psth > 0
    cnt.n_trial = sum(accumarray(iKey(:), n_trials, [], @max));
end
cnt.n_psth = n_psth;

% make string
cS = {};
if ~isnan(cnt.n_animal), cS{end+1} = count_str(cnt.n_animal, 'mouse', 'mice'); end
cS{end+1} = count_str(cnt.n_dataset, 'dataset', 'datasets');
cS{end+1} = count_str(cnt.n_trial, 'trial', 'trials');
if cnt.n_psth > cnt.n_dataset
    cS{end+1} = count_str(cnt.n_psth, 'neuron', 'neurons');
end
sCounts = strjoin(cS, ', ');

function s = count_str(n, sOne, sMany)
if n == 1, s = sprintf('%d %s', n, sOne); else, s = sprintf('%d %s', n, sMany); end
