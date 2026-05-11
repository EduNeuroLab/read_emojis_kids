%% ===== helper function =====
function betas = loadBetasFromMat(filepath)
    tmp = load(filepath);
    fn = fieldnames(tmp);
    for i = 1:numel(fn)
        v = tmp.(fn{i});
        if isstruct(v)
            fn2 = fieldnames(v);
            for j = 1:numel(fn2)
                v2 = v.(fn2{j});
                if isnumeric(v2) && ismatrix(v2) && all(size(v2) > 1)
                    betas = v2;
                    return
                end
            end
        end
        if isnumeric(v) && ismatrix(v) && all(size(v) > 1)
            betas = v;
            return
        end
    end
    error('Could not find a numeric matrix in: %s', filepath);
end