function safe_suptitle(txt, varargin)
    % SAFE_SUPTITLE.M
 
    if exist('sgtitle', 'file') == 2 || exist('sgtitle', 'builtin')
        sgtitle(txt, varargin{:});
    else
        try
            suptitle(txt);
        catch
            % Fallback: annotate as a figure-level text box
            annotation('textbox', [0 0.94 1 0.06], 'String', txt, ...
                'EdgeColor', 'none', 'HorizontalAlignment', 'center', ...
                'FontWeight', 'bold', 'FontSize', 13);
        end
    end
end
