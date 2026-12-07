function [ST, STa, V, Va, What, W] = rb_sim(theta, T, FT, X1, Zp)
% rough bergomi terminal prices
% theta = [xi0 H eta rho]

% params
xi0 = theta(1);
H = theta(2);
eta = theta(3);
rho = theta(4);
N = size(Zp, 1);
dt = T/N;
tL = (0:N-1)'*dt;

% rescale to T
What = T^H*X1(1:N, :);
W = sqrt(T)*X1(N+1:2*N, :);

% shocks at left points
m = size(W, 2);
What_l = [zeros(1, m); What(1:N-1, :)];
dW = diff([zeros(1, m); W]);
dWp = sqrt(dt)*Zp;
dB = rho*dW+sqrt(1-rho^2)*dWp;
drift = 0.5*eta^2*tL.^(2*H);

% path 1
V = xi0*exp(eta*What_l-drift);
ST = FT*exp(sum(-0.5*V*dt+sqrt(V).*dB, 1))';

% antithetic path 2
Va = xi0*exp(-eta*What_l-drift);
STa = FT*exp(sum(-0.5*Va*dt-sqrt(Va).*dB, 1))';
end
