s = serialport("COM3", 115200);   % cambia COM3 por tu puerto
configureTerminator(s, "LF");
pause(2);                         % espera a que el ESP32 termine de reiniciarse
flush(s);

k = 0;
while k < 200
    linea = readline(s);
    datos = str2double(split(strtrim(linea), ","));
    if numel(datos) ~= 2 || any(isnan(datos))
        fprintf('Linea ignorada: %s\n', linea);
        continue
    end
    k = k + 1;
    fprintf('codo = %.1f, muneca = %.1f\n', datos(1), datos(2));
end
clear s