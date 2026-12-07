function L1 = rb_cov(H, N)
% Cholesky factor of the covariance of [What(t_1..t_N); W(t_1..t_N)] on the
% unit grid t_i = i/N. Results are cached by (H, N).
%
% INPUTS
% H: Hurst exponent, between 0 and 0.5. Scalar.
% N: number of time steps. Scalar.
%
% OUTPUT
% L1: lower Cholesky factor, 2N x 2N, with L1 * L1' = Sigma.
%     For horizon T, rescale the What rows by T^H and the W rows by T^(1/2).
%
% EXAMPLE
% L1 = rb_cov(0.1, 100);   % then X1 = L1 * randn(200, M/2)
%

persistent cache
if isempty(cache)
    cache = containers.Map('KeyType', 'char', 'ValueType', 'any');
end
key = sprintf('%.15g_%d', H, N);
if isKey(cache, key)
    L1 = cache(key);
    return
end

a  = H + 0.5;
t  = (1:N)' / N;
[S, U] = ndgrid(t, t);
lo = min(S, U);
hi = max(S, U);

% Cov(What_s, What_t) = 2H int_0^s (s-u)^(H-1/2) (t-u)^(H-1/2) du, s < t.
% substitute v = (s-u)^a to remove the singularity, then rescale to [0, 1].
g   = @(x) (hi - lo + (hi == lo) + (x * lo.^a).^(1 / a)).^(H - 0.5);
C11 = 2 * H / a * lo.^a .* integral(g, 0, 1, 'ArrayValued', true);
C11 = triu(C11, 1) + triu(C11, 1)';
C11(1:N + 1:end) = t.^(2 * H);

% Cov(What_t_i, W_t_j) and Cov(W_t_i, W_t_j).
C12 = sqrt(2 * H) / a * (S.^a - (S - lo).^a);
C22 = lo;

Sigma = [C11, C12; C12', C22];
L1 = chol(Sigma + 1e-10 * eye(2 * N), 'lower');
cache(key) = L1;
end
