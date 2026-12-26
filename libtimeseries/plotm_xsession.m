function [hPL nVS pDiff pDiffRef R pR] = plotm_xsession(mX, varargin)
% mX: [subject * days * features]
% plot time course of session data
% 2018 HRK
color = [];
ebtype = [];
individual_style = '-';
varname = [];
estimator = [];
idx_ref = 1;   % index to reference for day-by-day comparison

process_varargin(varargin);

hPL=[]; pDiff = []; pDiffRef = []; R = []; pR = []; nVS = [];
nFeature = size(mX, 3);
nDay = size(mX, 2);
session_id = 1:nDay;
if isempty(estimator), estimator = @nanmean; end
cmap = color; clear('color');
if isempty(cmap), cmap = get_cmap(nFeature); end;
if ~is_arg('ebtype'), ebtype = 'bar'; end;

% difference from reference point
pDiffRef = NaN(nFeature, nDay);
% common mean
pDiff = NaN(nFeature, 1);

for iL=1:nFeature
    [~,hPL(iL,:)] = plot_xmyerr(1:nDay, mX(:,:,iL),'color', cmap(iL,:), ...
        'ebtype', ebtype,'individual_style', individual_style, 'estimator', estimator);
    hold on;
    % cound valid elements
    nVS(iL, :) = sum(~isnan(mX(:,:,iL)),1);
    % ANOVA
    % test whether it differs across days
    pDiff(iL) = anova1(mX(:,:,iL), [], 'off');
    % test whether it increase or decreases
    session_ids = repmat(session_id, [size(mX, 1) 1]);
    tmp = mX(:,:,iL);
    [R(iL, 1) pR(iL, 1)] = corr(session_ids(:), tmp(:), 'type','Spearman', 'rows', 'pairwise')
    switch(func2str(estimator))
        case {'mean','nanmean'}
            for iS = 1:length(session_id)
                if nnum( mX(:,idx_ref,iL) - mX(:, iS, iL) ) > 0
                    [~, pDiffRef(iL, iS)] = ttest(mX(:,1,iL) - mX(:, iS, iL));
                end
            end
        case {'median','nanmedian'}
            for iS = 1:length(session_id)
                if nnum( mX(:,idx_ref,iL) - mX(:, iS, iL) ) > 0
                    [~, pDiffRef(iL, iS)] = signrank(mX(:,1,iL) - mX(:, iS, iL));
                end
            end
    end
end

yl = ylim();
% mark significance
y_off = linspace(yl(2) * 0.9, yl(2) * 0.98, nFeature);
for iL = 1:nFeature
    y = ones(size(session_id)) * y_off(iL)
    plot( session_id( pDiffRef(iL,:) < .05 ), y( pDiffRef(iL,:) < .05), 'h', ...
        'color', cmap(iL,:), 'markerfacecolor', cmap(iL,:), 'markersize', 5);
end

if ~isempty(varname) && length(varname) == size(mX,3)
    % add stats
    if numel(varname) == nFeature
        for iL = 1:nFeature
            varname{iL} = [varname{iL} sprintf('(pD=%s,R=%.2f(p=%s))', p2s(pDiff(iL)), R(iL), p2s(pR(iL)))];
        end
    end
    legend(hPL(:,1), varname);
end
hold off;
xlabel('Days from start');
