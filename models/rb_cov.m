function L1 = rb_cov(H, N)
% cholesky of cov of [What; W], cached

% cache lookup
persistent cache
if isempty(cache)
    cache = containers.Map('KeyType', 'char', 'ValueType', 'any');
end
key = sprintf('%.15g_%d', H, N);
if isKey(cache, key)
    L1 = cache(key);
    return
end

% grid
a = H+0.5;
t = (1:N)'/N;
[S, U] = ndgrid(t, t);
lo = min(S, U);
hi = max(S, U);

% cov(What, What)
g = @(x) (hi-lo+(hi == lo)+(x*lo.^a).^(1/a)).^(H-0.5);
C11 = 2*H/a*lo.^a.*integral(g, 0, 1, 'ArrayValued', true);
C11 = triu(C11, 1)+triu(C11, 1)';
C11(1:N+1:end) = t.^(2*H);

% cov(What, W) and cov(W, W)
C12 = sqrt(2*H)/a*(S.^a-(S-lo).^a);
C22 = lo;

% cholesky
sigma = [C11, C12; C12', C22];
L1 = chol(sigma+1e-10*eye(2*N), 'lower');
cache(key) = L1;
end
