function DCM = specify_dcm(Y, info, cfg)
% SPECIFY_DCM  Build a resting-state spectral DCM from ROI time series.
%
%   DCM = specify_dcm(Y, info, cfg)
%
%   Y    : T x R time series (from extract_timeseries)
%   info : ROI info (names and centres)
%   cfg  : config() struct (TR, TE)
%
% Same structure the SPM GUI builds ("Specify" in the DCM window), but
% without the GLM / VOI files: RABIES already removed the noise.

[T, R] = size(Y);

% --- Model: which connections exist ---------------------------------------
DCM.a = ones(R, R);           % A: fully connected (every region -> every region)
DCM.b = zeros(R, R, 0);       % B: no modulation (no task)
DCM.c = zeros(R, 0);          % C: no external input (resting state)
DCM.d = zeros(R, R, 0);       % D: no nonlinear terms

% --- Data -------------------------------------------------------------------
DCM.Y.y    = Y;               % BOLD time series, one column per region
DCM.Y.dt   = cfg.TR;          % sampling interval (s)
DCM.Y.X0   = ones(T, 1);      % confounds: only the mean
DCM.Y.name = {info.name};
DCM.Y.Q    = spm_Ce(ones(1, R) * T);

for r = 1:R                   % region descriptions (as in SPM VOI files)
    DCM.xY(r).name = info(r).name;
    DCM.xY(r).xyz  = info(r).xyz';
    DCM.xY(r).u    = Y(:, r);
end

% --- No experimental input (a "null" input is required by SPM) ----------
DCM.U.u    = zeros(T, 1);
DCM.U.name = {'null'};
DCM.U.dt   = cfg.TR;

% --- Sizes and timing -------------------------------------------------------
DCM.n      = R;               % number of regions
DCM.v      = T;               % number of volumes
DCM.TE     = cfg.bold.TE;     % only a record: the TE used is DCM.M.bold.TE (estimate_dcm)
DCM.delays = repmat(cfg.TR / 2, 1, R);

% --- Options: spectral DCM (cross spectral densities) --------------------
DCM.options.nonlinear  = 0;   % bilinear
DCM.options.two_state  = 0;   % one neuronal state per region
DCM.options.stochastic = 0;   % not stochastic DCM
DCM.options.centre     = 0;
DCM.options.induced    = 1;   % 1 = spectral (CSD)
DCM.options.analysis   = 'CSD';
end
