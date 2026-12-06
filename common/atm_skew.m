function psi = atm_skew(k, iv, nPts)
% ATM_SKEW  At-the-money implied-vol skew psi = d(sigma_imp)/dk at k = 0.
%   Fits a straight line  iv ~ a + psi*k  by least squares through the nPts
%   points with the smallest |k| and returns the slope psi.
%
% INPUTS
%   k    : log-moneyness ln(K/F) of one expiry, vector
%   iv   : implied vols (decimals) at those k, same length as k
%   nPts : (optional) number of points nearest k = 0 to use, default 5
%
% OUTPUT
%   psi  : ATM skew (per unit of k). Negative for equity indices.
%
% Example (market skew of expiry j):
%   in  = mkt.j == j;
%   psi = atm_skew(mkt.k(in), mkt.ivMkt(in));

if nargin < 3, nPts = 5; end
k  = k(:);  iv = iv(:);
ok = isfinite(k) & isfinite(iv);
k  = k(ok); iv = iv(ok);
if numel(k) < 2
    psi = NaN;                     % not enough points for a line
    return
end

[~, ord] = sort(abs(k));           % closest to the money first
use = ord(1:min(nPts, numel(k)));
p   = polyfit(k(use), iv(use), 1); % p(1) = slope, p(2) = intercept
psi = p(1);
end
