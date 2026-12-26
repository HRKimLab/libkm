% DEMO_POPULATION_ANALYSIS_FRAMEWORK An demo script shoing population
% analysis framework.
%
% This script consists of two parts.
% 1) In the first part, it load and combines analysis results across subjects
%    It loads aPD big table and psth time course data.
% 2) it shows examples of how you can do population analyses
%
% Note that the philosophy of this framework is:
% 'load everything altogether. Then you filter them to dissect the data'
% So if you are partially loading data using 'if' statement, or loading
% data in a multiple different sections (not just in the beginning). You
% are not maximally utilizing this framework.
%
% Also, functions have help doc. type >> help (func name) for info.
% 
% see also DEMO_POPULATION_ANALYSIS_FUNCTIONS, DEMO_TIMECOURSE_DATA_ANALYSIS, DEMO_SAVE_SU_RESULTS
%
% 2020 HRK

% add paths
CURR_DIR = pwd();
KM_DIR = fileparts(fileparts(fileparts(CURR_DIR)));
addpath([KM_DIR filesep 'km_export_essential']);
addpath([KM_DIR filesep 'km_public\libkm\libbigtable\']);
addpath([KM_DIR filesep 'km_public\libkm\libtimeseries\']);
addpath([KM_DIR filesep 'km_public\libkm\libpopulation\']);
addpath([KM_DIR filesep 'km_public\libkm\libutil\']);


ANALYSIS_ROOT  = 'Z:\km_lab\libkm\demo\result'; % for HyungGoo
% ANALYSIS_ROOT  = [CURR_DIR filesep 'DemoAnalysisRoot' filesep];

% set cell numbers of interest for each monkey
MonkOfInterest =	[159	209		210	  211	 213	214	  215	  217	 218	219]; % 248 is missing
SessionOfInterest = {1:100, 1:100, 1:100, 1:100, 1:100, 1:100, 1:100, 1:100, 1:100, 1:100};
 
ResultsExt={}; ResultsHeader={};
nResults = 0; ResultsMultipleDelims=[];

nResults = nResults + 1;
ResultsExt{nResults} = 'ep2_';
ResultsHeader{nResults} = {'CELL', 'Date', 'sTime', 'Protocol', 'ParamMethod', 'VStimType', 'nTrial', 'nCorr', 'mDuration', 'mITI', ... % total
    'nStimCond', 'StimConds', 'nRew', 'nTarDist', 'nVisGain', 'mITIBreak', 'nITIBreak', 'FreeMoveDur'};
ResultsSummary{nResults} = 'exp_params.dat'
ResultsMultipleDelims(nResults) = 0;

nResults = nResults + 1;
ResultsExt{nResults} = 'beh_';
ResultsHeader{nResults} = 'CELL	durTILick	durITILick	impLick	antLick	postLick	impUnLick	antUnLick	postUnLick	elapsed_time	avgSpd_TI	maxSpd_TI	avgSpd_ITI	maxSpd_ITI	impSpd	antSpd	postSpd	impUnSpd	antUnSpd	postUnSpd';
ResultsSummary{nResults} = 'beh.dat'
ResultsMultipleDelims(nResults) = 0;

nResults = nResults + 1;
ResultsExt{nResults} = 'fr_';
ResultsHeader{nResults} = 'CELL	VStim	Cue500	CueOn_RewOn	Rew500	ITI	BefMoveOnTI	AftMoveOnTI	BefMoveOnITI	AftMoveOnITI	Cue2000	Rew2000	UnexpRew2000	BaseLine';
ResultsSummary{nResults} = 'fr_norm.dat'
ResultsMultipleDelims(nResults) = 0;

%% load data
% LoadPopulationDataKey;
% LoadPopulationData;
LoadPopulationData5Key;

% we can also load cell array of matlab file or text array. 
% This is commented out for now.
% %% load table data (tuning curves)
% nTC = 0; TCExt = {}; TCSummary = {}; TCColumnIntegrity=[]; TCMatInfo={};
% 
% nTC = nTC + 1;
% TCExt{nTC} = '.mat';
% % TCSummary{nTC} = {'Z:\HyungGoo\Analysis\27\trial_data\', 'Z:\HyungGoo\Analysis\32\trial_data\', 'Z:\HyungGoo\Analysis\36\trial_data\', 'Z:\HyungGoo\Analysis\37\trial_data\', 'Z:\HyungGoo\Analysis\38\trial_data\'};
% TCSummary{nTC} = 'trial_data\';
% TCColumnIntegrity(nTC) = 0;
% TCMatInfo{nTC} = 'one_time_params';
% 
% nTC = nTC + 1;
% TCExt{nTC} = '.mat';
% TCSummary{nTC} = 'trial_data\';
% TCColumnIntegrity(nTC) = 0;
% TCMatInfo{nTC} = 'trial_data';
% 
% % nTC = nTC + 1;
% % TCExt{nTC} = '.mat';
% % TCSummary{nTC} = 'trial_data\';
% % TCColumnIntegrity(nTC) = 0;
% % TCMatInfo{nTC} = 'neuron_data';
% % 
% % LoadTuningCurves;
% LoadTuningCurvesKey;
% % transfer mNeuronData elements to individual rows
% DistributeNeuronMap;
% % generate superset of aPD and TCunitkey and match row orders
% MatchNeuronKey;

%% pre-filter aPD data
% remove rows if all data values are NaNs
bElim = all(isnan(aPD(:, 6:end)), 2);
aPD = aPD(~bElim,:);

%% set boolean flags for set operations
bALL = true(size(aPD,1),1);
bSomeSubjects = ismember(aPD(:,1), [241 243 244]);
bNeuron = aPD(:,4) == 0 & aPD(:,5) == 1;
bBeh = (aPD(:,4) == -1 & aPD(:,5) == -1);

transfer_beh_to_neurons;
%% load psths
MICE = MonkOfInterest;

% psths ab reward onset
lick_RewOn = load_psth_files('lick_ab_RewOn.mat', MICE, 'analysis_root', ANALYSIS_ROOT,'verbose', 1);
loc_RewOn = load_psth_files('loc_ab_RewOn.mat', MICE, 'analysis_root', ANALYSIS_ROOT,'verbose', 1);

%%
global gP
gP.orient = 0;
gP.show_label = 1;   % keep label in formatfig() 
gP.show_title = 0;   % keep title in formatfig()
gP.save = 0;         % save figure ?
gP.cmap = @autumn;

IND_PSTH = 0;   

%% task parameters and behaviors
setfig(2,2, 'Examples of analyses on task variable and behaviors');
gna;
plot_bargrp(aPD(:, ep2_nTrial), aPD(:, 1), 'show_mc', 0);
xlabel('Animal #'); ylabel('# of trials');
gna;
plot_bargrp(aPD(:, ep2_mDuration)/1000, aPD(:, 1));
xlabel('Animal #'); ylabel('trial duration (s)');
gna;
plot_scatter( aPD(:, beh_avgSpd_TI), aPD(:, beh_antLick), aPD(:,1) );
xlabel('Avg. speed (cm/s)'); ylabel('Ant. lick (lick/s)');
gna;
plot_barpair(aPD(:, [beh_impLick beh_antLick beh_postLick]));
set(gca,'xticklabel', {'Baseline', 'Ant. lick','Post-rew lick'});
ylabel('Lick (lick/s)');
%% neural responses
setfig(2,2, 'Examples of analyses on neural responses');
gna;
plot_barpair( aPD(bNeuron, [fr_Cue2000	fr_Rew2000	fr_UnexpRew2000]) );
set(gca,'xticklabel',{'Trial start','Exp. rew','Unexp. rew'});
xlabel('Task events'); ylabel('DA (zscore)');

gna;
plotsqscatter(aPD(bNeuron, [fr_Rew2000	]), aPD(bNeuron, [fr_UnexpRew2000]) )   
xlabel('DA, Exp rew (z)');ylabel('DA, Unexp rew (z)');

gna;
plot_scatter(aPD(bNeuron, beh_antLick),  aPD(bNeuron, [fr_UnexpRew2000]) - aPD(bNeuron, [fr_Rew2000	]) )   
xlabel('Ant. lick (lick/s)'); ylabel('DA(z), Unexp rew - Exp rew');
%% plot population time courses
% lick_RewOn = lick_TS;
% loc_RewOn = loc_TS;
% ft_lick_RewOn = filter_psth_by_n(lick_RewOn,'n_grp', 1);
% ft_loc_RewOn = filter_psth_by_n(loc_RewOn,'n_grp', 1);
ft_lick_RewOn = filter_psth_group(lick_RewOn,'argmax_gnumel');
ft_loc_RewOn = filter_psth_group(loc_RewOn,'argmax_gnumel');

setfig(1,2, 'Examples of analyses on time courses');
gna;
plot_mpsths(ft_lick_RewOn , 'event_header', 'RewOn','adjust_x_anyway', 1, 'x', [-8 4]);
xlabel('Time from reward (s)'); ylabel('Lick (lick/s)');
gna;
plot_mpsths(ft_loc_RewOn , 'event_header', 'RewOn', 'individual_psths', 1,'adjust_x_anyway',1, 'x', [-8 4]);
xlabel('Time from reward (s)'); ylabel('Running speed (cm/s)');
%% for each mouse or session
ft_lick_RewOn = filter_psth(ft_lick_RewOn, fullfact_vararg(NaN, 1:11, NaN, NaN, NaN));
ft_loc_RewOn = filter_psth(ft_loc_RewOn, fullfact_vararg(NaN, 1:11, NaN, NaN, NaN));
plot_mpsths_foreach(ft_lick_RewOn, 'subject', 'individual_psths', 1, 'adjust_x_anyway', 1, 'x', [-8 4]);
plot_mpsths_foreach(ft_lick_RewOn, 'session', 'adjust_x_anyway', 1, 'x', [-8 4]);