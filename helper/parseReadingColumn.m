%% ===== helper function =====
function x = parseReadingColumn(col)
    col = string(col);
    x = nan(size(col));

    for i = 1:numel(col)
        s = strtrim(col(i));

        if s == "" || lower(s) == "nan"
            continue
        end

        % numeric
        val = str2double(s);
        if ~isnan(val)
            x(i) = val;
            continue
        end

        % <2
        if startsWith(s, "<")
            x(i) = 1;
            continue
        end

        % >96
        if startsWith(s, ">")
            x(i) = 98;
            continue
        end

        % range a-b → midpoint
        if contains(s, "-")
            parts = split(s, "-");
            a = str2double(parts(1));
            b = str2double(parts(2));
            if ~isnan(a) && ~isnan(b)
                x(i) = (a + b) / 2;
            end
        end
    end
end
