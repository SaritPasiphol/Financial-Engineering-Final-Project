function P = heston_price(Theta, F, D, T, K, isCall)
% heston pricing using the formula stated in 3.2 Heston (the little heston trap thing)
% INPUTS
% Theta = [v0 kappa theta delta rho]. All scalar.
% F = forward price. Scalar.
% D = discount factor. Scalar
% T = time to maturity. Scalar.
% K = strike prices. Col vec
% isCall = true for call, false for put
% OUTPUT
% P = option prices. Col

up_bound = inf; % bound for integral
v0 = Theta(1);
kappa = Theta(2);
theta = Theta(3);
delta = Theta(4);
rho = Theta(5);

K = K(:);
isCall = logical(isCall(:));
if isscalar(isCall)
    isCall = repmat(isCall, size(K));
end

n = numel(K);
cf = @(u) heston_cf(u, v0, kappa, theta, delta, rho, T, F);
f = @(u) [real((exp(-1i * u * log(K)) * cf(u - 1i))/(1i * u * F)); real((exp(-1i * u * log(K)) * cf(u))/(1i * u))];

% integral with lower bound 1e-8 to avoid div by zero and up_bound to inf
I = integral(f, 1e-8, up_bound, 'ArrayValued', true, 'RelTol', 1e-8, 'AbsTol', 1e-10);
P1 = 1/2 + I(1:n)/pi;
P2 = 1/2 + I(n+1: 2*n)/pi;
C = D * (F * P1 - K .* P2);

P = C;
P(~isCall) = C(~isCall) - D * (F - K(~isCall));

end

function phi = heston_cf(u, v0, kappa, theta, delta, rho, T, F)
beta = kappa - rho * delta * 1i * u;
d = sqrt(beta^2 + delta^2 * (1i * u + u^2));
g = (beta - d) / (beta + d);
A = (kappa * theta * ((beta - d)*T - 2*log((1 - g*exp(-d * T))/(1-g))))/(delta^2);
B = ((beta - d) * (1 - exp(-d * T)))/(delta^2 * (1 - g * exp(-d * T)));
phi = exp(1i * u * log(F) + A + B*v0);
end