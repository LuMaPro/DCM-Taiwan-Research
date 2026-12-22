function [g,dgdx] = gx_fmri_custom(x,u,P,M)
% GX_FMRI_CUSTOM  BOLD signal model with configurable constants.
%
% Copy of SPM12 spm_gx_fmri.m (r7771, Karl Friston & Klaas Enno Stephan,
% Wellcome Trust Centre for Neuroimaging, GPL). The ONLY change: the
% biophysical constants are read from M.bold / M.hemo (set in config.m)
% instead of being fixed to 1.5T human values.
%
% g    - BOLD response (%)
% x    - state vector     (see fx_fmri_custom)
% P    - parameter vector (see fx_fmri_custom)
% M    - model specification structure, with M.bold and M.hemo
%
% Stephan KE, Weiskopf N, Drysdale PM, Robinson PA, Friston KJ (2007)
% Comparing hemodynamic models with DCM. NeuroImage 38: 387-401.

% Biophysical constants (from config.m)                 <-- CHANGED
%==========================================================================
TE  = M.bold.TE;      % time to echo (s)                SPM: 0.04
V0  = M.bold.V0;      % resting venous volume (%)       SPM: 4
r0  = M.bold.r0;      % intravascular relaxation (Hz)   SPM: 25
nu0 = M.bold.nu0;     % frequency offset (Hz)           SPM: 40.3
E0  = M.hemo.E0;      % resting oxygen extraction       SPM: 0.4

% estimated region-specific ratios of intra- to extra-vascular signal
%--------------------------------------------------------------------------
ep  = M.bold.epsilon*exp(P.epsilon);   % SPM: 1*exp(P.epsilon)   <-- CHANGED

%-Coefficients in BOLD signal model
%==========================================================================
k1  = 4.3*nu0*E0*TE;
k2  = ep*r0*E0*TE;
k3  = 1 - ep;

%-Output equation of BOLD signal model
%==========================================================================
v   = exp(x(:,4));
q   = exp(x(:,5));
g   = V0*(k1 - k1.*q + k2 - k2.*q./v + k3 - k3.*v);

if nargout == 1, return, end


%-derivative dgdx
%==========================================================================
[n m]      = size(x);
dgdx       = cell(1,m);
[dgdx{:}]  = deal(sparse(n,n));
dgdx{1,4}  = diag(-V0*(k3.*v - k2.*q./v));
dgdx{1,5}  = diag(-V0*(k1.*q + k2.*q./v));
dgdx       = spm_cat(dgdx);
