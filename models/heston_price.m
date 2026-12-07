function P = heston_price(theta, F, D, T, K, is_call)
% heston price, closed form
% theta = [v0 kappa theta_v delta rho]

% params
up_bound = inf;
v0 = theta(1);
kappa = theta(2);
theta_v = theta(3);
delta = theta(4);
rho = theta(5);

% inputs to columns
K = K(:);
is_call = logical(is_call(:));
if isscalar(is_call)
    is_call = repmat(is_call, size(K));
end

% integrands
n = numel(K);
cf = @(u) heston_cf(u, v0, kappa, theta_v, delta, rho, T, F);
f = @(u) [real((exp(-1i*u*log(K))*cf(u-1i))/(1i*u*F));
          real((exp(-1i*u*log(K))*cf(u))/(1i*u))];

% integrate
I = integral(f, 1e-8, up_bound, 'ArrayValued', true, ...
    'RelTol', 1e-8, 'AbsTol', 1e-10);
P1 = 1/2+I(1:n)/pi;
P2 = 1/2+I(n+1:2*n)/pi;

% call, put by parity
C = D*(F*P1-K.*P2);
P = C;
P(~is_call) = C(~is_call)-D*(F-K(~is_call));
end

function phi = heston_cf(u, v0, kappa, theta_v, delta, rho, T, F)
% char. function
beta = kappa-rho*delta*1i*u;
d = sqrt(beta^2+delta^2*(1i*u+u^2));
g = (beta-d)/(beta+d);
egT = g*exp(-d*T);
A = kappa*theta_v*((beta-d)*T-2*log((1-egT)/(1-g)))/delta^2;
B = (beta-d)*(1-exp(-d*T))/(delta^2*(1-egT));
phi = exp(1i*u*log(F)+A+B*v0);
end
