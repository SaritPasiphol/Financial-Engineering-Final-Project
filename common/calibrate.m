function [ThetaHat, rmse, info] = calibrate(model, mkt, x0List, lb, ub, rbBank)
% CALIBRATE  Multi-start least-squares fit of implied vols on the calibration set.
%   Inputs : model 'bs'|'heston'|'rb'
%            x0List cell array of start vectors (or matrix, one start per row)
%            lb, ub bounds (same length as a start vector)
%            rbBank (rb only) bank with H and X1 set when Theta = [eta rho]
%   Outputs: ThetaHat best free-parameter vector (column)
%            rmse     best in-sample RMSE = sqrt(resnorm/n)
%            info     struct: time, allRmse, allTheta, exitflags, nCal
%   Example: [s,r,i] = calibrate('bs', mkt, {0.2}, 0.01, 1, []);
    if nargin < 6, rbBank = []; end
    if isnumeric(x0List), x0List = num2cell(x0List, 2); end
    idx = logical(mkt.isCal(:));
    n   = nnz(idx);
    opts = optimoptions('lsqnonlin', 'Display', 'iter', ...
        'FiniteDifferenceStepSize', 1e-3, 'MaxIterations', 100);
    
    nS = numel(x0List);
    allRmse = inf(nS,1); allTheta = cell(nS,1); flags = nan(nS,1);
    tic;
    for s = 1:nS
        x0 = x0List{s}(:);
        fun = @(x) iv_residuals(model, x, mkt, idx, rbBank);
        try
            [x, resnorm, ~, flag] = lsqnonlin(fun, x0, lb(:), ub(:), opts);
            allRmse(s) = sqrt(resnorm / n);
            allTheta{s} = x;  flags(s) = flag;
        catch ME
            warning('Start %d failed: %s', s, ME.message);
        end
    end
    [rmse, best] = min(allRmse);
    ThetaHat = allTheta{best};
    info = struct('time', toc, 'allRmse', allRmse, 'allTheta', {allTheta}, ...
        'exitflags', flags, 'nCal', n, 'bestStart', best);
end