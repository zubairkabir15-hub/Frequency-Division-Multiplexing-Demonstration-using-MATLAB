clc; 
close all; 
clear;
%% parameter
Fc = 40000;    
Fs = 100000;    
x = input('Enter the time you want to talk for ');  
dt = 1/Fs;                              
t = (0:1/Fs:x-dt); 
N=length(t);
freq = -Fs/2:(Fs/N):(Fs/2)-(Fs/N);
%% carrier
%due to the sampling frequency the 
% interpolation of the carrier signal is not smooth.
Carrier = (cos(2*pi*Fc*t));
fCarrier = (fftshift(fft(Carrier)));
%% signal
% recording
recObj = audiorecorder(Fs,16,1);         
disp('Start speaking.')
recordblocking(recObj, x);
disp('End of Recording.');
Signal=(getaudiodata(recObj))';
%filter designing for the signal
Order = 2;
%normalized frequency is needed as argument for teh butter function
F1 = 1000 / (Fs/2);
F2 = 4000 / (Fs/2);

[b,a] = butter(Order, [F1, F2], 'bandpass');
Signal = filter(b, a, Signal);
fSignal = (fftshift(fft(Signal)));
 %% MODULATION
 
Modulated = Signal.*Carrier;
fMod = (fftshift(fft(Modulated)));
%% DEMODULATION

%coherant detection
DS1 = 2* Modulated.*Carrier;
%lpf
[e,f] = butter(Order*2,(Fc/(Fs/2)),'low');
DS2 = filter(e,f,DS1);
fDemod = (fftshift(fft(DS2)));

%% PLOTTING(TIME DOMAIN)

%signal
figure (1)
subplot(211) 
plot(t,Signal);
title('Time Domain Representation of Signal');  
xlabel('Time');
ylabel('Magnitude');

%carrier
subplot(212)                                              
plot(t(1:100),Carrier(1:100));
title('Time Domain Representation of Carrier Wave');  
xlabel('Time');
ylabel('Magnitude');

%modulated
figure (2)
subplot(211)       
plot(t,Modulated)
title('Modulated Signal');  
xlabel('Time');
ylabel('Magnitude');

%demodulated signal
subplot(212) 
plot(t,DS2)
title('Demodulated Signal');  
xlabel('Time');
ylabel('Magnitude');

%% PLOTTING(FREQUENCY DOMAIN)

figure (3)
%carrier
subplot(212)
plot(freq,abs(fCarrier)/N);
title('Frequency Domain Carrier Wave');  
xlabel('Frequency');
ylabel('Magnitude');
%signal
subplot(211)
plot(freq,abs(fSignal)/N);
title('Frequency Domain Signal');  
xlabel('Frequency');
ylabel('Magnitude');


figure (4)
%modulated
subplot(211)
plot(freq,abs(fMod)/N)
title('Frequency Domain Modulated Signal');  
xlabel('Frequency');
ylabel('Magnitude');

%demodulated
subplot(212)
plot(freq,abs(fDemod)/N);
title('Frequency Domain Demodulated Signal');  
xlabel('Frequency');
ylabel('Magnitude');
%% Voice output
disp('The original Signal.');
sound(Signal,Fs,8);
pause(4);
disp('The Demodulated Signal.');
sound(DS2,Fs,8)