function tf = isTitDrawing(drawing)
% Supported CAD revisions, including saved v3.1 configurations.
tf = isfield(drawing,'model') && any(strcmp(drawing.model, {'TIT v3.1','TIT v3.5'}));
end
