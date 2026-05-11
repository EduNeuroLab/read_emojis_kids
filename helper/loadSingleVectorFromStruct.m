function vec = loadSingleVectorFromStruct(filePath)
    tmp = load(filePath);
    fn = fieldnames(tmp);
    vec = [];
    for i = 1:numel(fn)
        v = tmp.(fn{i});
        if isnumeric(v) && isvector(v) && numel(v) > 1
            vec = v(:);
            return
        end
    end
    error('Could not find a numeric vector in: %s', filePath);
end