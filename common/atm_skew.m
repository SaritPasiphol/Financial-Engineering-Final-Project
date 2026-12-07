function psi = atm_skew(k, iv, n_pts)
% ATM skew psi = d iv / dk at k = 0

if nargin < 3
    n_pts = 5;
end

% drop NaNs
k = k(:);
iv = iv(:);
ok = isfinite(k) & isfinite(iv);
k = k(ok);
iv = iv(ok);
if numel(k) < 2
    psi = NaN;
    return
end

% line fit near k = 0
[~, ord] = sort(abs(k));
use = ord(1:min(n_pts, numel(k)));
p = polyfit(k(use), iv(use), 1);
psi = p(1);
end
