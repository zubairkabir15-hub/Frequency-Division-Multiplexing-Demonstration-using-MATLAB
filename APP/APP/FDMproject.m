clc; 
close all; 
clear;
%% parameter
Fc1 = 10000;
Fc2 = 20000; 
Fc3 = 30000;
Fs = 150000;    
x = input('Enter the time you want to talk for ');  
dt = 1/Fs;                              
t = (0:1/Fs:x-dt); 
N=length(t);
freq = -Fs/2:(Fs/N):(Fs/2)-(Fs/N);
%% carrier
%due to the sampling frequency the 
% interpolation of the carrier signal is not smooth.
Carrier1 = (cos(2*pi*Fc1*t));
Carrier2 = (cos(2*pi*Fc2*t));
Carrier3 = (cos(2*pi*Fc3*t));
fCarrier1 = (fftshift(fft(Carrier1)));
fCarrier2 = (fftshift(fft(Carrier2)));
fCarrier3 = (fftshift(fft(Carrier3)));
%% signal
% recording
recObj1 = audiorecorder(Fs,16,1);         
disp('Start speaking person-1.')
recordblocking(recObj1, x);
disp('End of Recording.');
Signal1=(getaudiodata(recObj1))';


recObj2 = audiorecorder(Fs,16,1);         
disp('Start speaking person-2.')
recordblocking(recObj2, x);
disp('End of Recording.');
Signal2=(getaudiodata(recObj2))';

recObj3 = audiorecorder(Fs,16,1);         
disp('Start speaking person-3.')
recordblocking(recObj3, x);
disp('End of Recording.');
Signal3=(getaudiodata(recObj3))';
%filter designing for the signal
Order = 2;
%normalized frequency is needed as argument for teh butter function
F1 = 100 / (Fs/2);
F2 = 4000 / (Fs/2);

[b,a] = butter(Order, [F1, F2], 'bandpass');
Signal1 = filter(b, a, Signal1);
Signal2 = filter(b, a, Signal2);
Signal3 = filter(b, a, Signal3);
fSignal1 = (fftshift(fft(Signal1)));
fSignal2 = (fftshift(fft(Signal2)));
fSignal3 = (fftshift(fft(Signal3)));
 %% MODULATION
 
Modulated1 = Signal1.*Carrier1;
fMod1 = (fftshift(fft(Modulated1)));

Modulated2 = Signal2.*Carrier2;
fMod2 = (fftshift(fft(Modulated2)));

Modulated3 = Signal3.*Carrier3;
fMod3 = (fftshift(fft(Modulated3)));

%% FDM
FDM=Modulated1+Modulated2+Modulated3;

fFDM=(fftshift(fft(FDM)));

%% DEMODULATION
%bpf
Freq1 = (Fc1-4000) / (Fs/2);
Freq2 = (Fc1+4000) / (Fs/2);
[num1,den1] = butter(Order,[Freq1,Freq2],'bandpass');

Freq1 = (Fc2-4000)/ (Fs/2);
Freq2 = (Fc2+4000) / (Fs/2);
[num2,den2] = butter(Order,[Freq1,Freq2],'bandpass');

Freq1 = (Fc3-4000)/ (Fs/2);
Freq2 = (Fc3+4000) / (Fs/2);
[num3,den3] = butter(Order,[Freq1,Freq2],'bandpass');

DS1=filter(num1,den1,Modulated1);
DS2=filter(num2,den2,Modulated2);
DS3=filter(num3,den3,Modulated3);

%coherant detection
DS11 = 2* DS1.*Carrier1;
DS12 = 2* DS2.*Carrier2;
DS13 = 2* DS3.*Carrier3;
%lpf
[e1,f1] = butter(Order*2,(4000/(Fs/2)),'low');
DS21 = filter(e1,f1,DS11);
fDemod1 = (fftshift(fft(DS21)));

%lpf
[e2,f2] = butter(Order*2,(4000/(Fs/2)),'low');
DS22 = filter(e2,f2,DS12);
fDemod2 = (fftshift(fft(DS22)));


%lpf
[e3,f3] = butter(Order*2,(4000/(Fs/2)),'low');
DS23 = filter(e3,f3,DS13);
fDemod3 = (fftshift(fft(DS23)));
%% PLOTTING(TIME DOMAIN)

%signal
figure (1)
subplot(611) 
plot(t,Signal1);
title('Time Domain Representation of Recorder-Signal-1');  
xlabel('Time');
ylabel('Magnitude');

subplot(612) 
plot(t,Signal2);
title('Time Domain Representation of Recorded Signal-2');  
xlabel('Time');
ylabel('Magnitude');

subplot(613) 
plot(t,Signal3);
title('Time Domain Representation of Recorded Signal-3');  
xlabel('Time');
ylabel('Magnitude');
%carrier
subplot(614)                                              
plot(t(1:100),Carrier1(1:100));
title('Time Domain Representation of Carrier Wave-1');  
xlabel('Time');
ylabel('Magnitude');

subplot(615)
plot(t(1:100),Carrier2(1:100));
title('Time Domain Representation of Carrier Wave-2');  
xlabel('Time');
ylabel('Magnitude');

subplot(616)
plot(t(1:100),Carrier3(1:100));
title('Time Domain Representation of Carrier Wave-3');  
xlabel('Time');
ylabel('Magnitude');

%modulated
figure (2)
subplot(611)       
plot(t,Modulated1)
title('Modulated Signal-1');  
xlabel('Time');
ylabel('Magnitude');

subplot(612)       
plot(t,Modulated2)
title('Modulated Signal-2');  
xlabel('Time');
ylabel('Magnitude');

subplot(613)       
plot(t,Modulated3)
title('Modulated Signal-3');  
xlabel('Time');
ylabel('Magnitude');


%demodulated signal
subplot(614) 
plot(t,DS21)
title('Demodulated Signal-1');  
xlabel('Time');
ylabel('Magnitude');

subplot(615) 
plot(t,DS22)
title('Demodulated Signal-2');  
xlabel('Time');
ylabel('Magnitude');


subplot(616) 
plot(t,DS23)
title('Demodulated Signal-3');  
xlabel('Time');
ylabel('Magnitude');

figure(3)
subplot(211)
plot(t,FDM);
title('Time domain representation of FDM');
xlabel('Time');
ylabel('Magnitude');

subplot(212)
plot(freq,abs(fFDM)/N);
title('Frequency domain representation of FDM');
xlabel('Frequency');
ylabel('Magnitude');


%% PLOTTING(FREQUENCY DOMAIN)

figure (4)

%signal
subplot(611)
plot(freq,abs(fSignal1)/N);
title('Frequency Domain Signal-1');  
xlabel('Frequency');
ylabel('Magnitude');

subplot(612)
plot(freq,abs(fSignal2)/N);
title('Frequency Domain Signal-2');  
xlabel('Frequency');
ylabel('Magnitude');

subplot(613)
plot(freq,abs(fSignal3)/N);
title('Frequency Domain Signal-3');  
xlabel('Frequency');
ylabel('Magnitude');
%carrier

subplot(614)
plot(freq,abs(fCarrier1)/N);
title('Frequency Domain Carrier Wave-1');  
xlabel('Frequency');
ylabel('Magnitude');

subplot(615)
plot(freq,abs(fCarrier2)/N);
title('Frequency Domain Carrier Wave-2');  
xlabel('Frequency');
ylabel('Magnitude');

subplot(616)
plot(freq,abs(fCarrier3)/N);
title('Frequency Domain Carrier Wave-3');  
xlabel('Frequency');
ylabel('Magnitude');



figure (5)
%modulated
subplot(611)
plot(freq,abs(fMod1)/N)
title('Frequency Domain Modulated Signal-1');  
xlabel('Frequency');
ylabel('Magnitude');

subplot(612)
plot(freq,abs(fMod2)/N)
title('Frequency Domain Modulated Signal-2');  
xlabel('Frequency');
ylabel('Magnitude');

subplot(613)
plot(freq,abs(fMod3)/N)
title('Frequency Domain Modulated Signal-3');  
xlabel('Frequency');
ylabel('Magnitude');
%demodulated
subplot(614)
plot(freq,abs(fDemod1)/N);
title('Frequency Domain Demodulated Signal-1');  
xlabel('Frequency');
ylabel('Magnitude');

subplot(615)
plot(freq,abs(fDemod2)/N);
title('Frequency Domain Demodulated Signal-2');  
xlabel('Frequency');
ylabel('Magnitude');

subplot(616)
plot(freq,abs(fDemod3)/N);
title('Frequency Domain Demodulated Signal-3');  
xlabel('Frequency');
ylabel('Magnitude');
%% Voice output


disp('The original Signal-1.');
sound(Signal1,Fs,8);
pause(4);
disp('The Demodulated Signa-1.');
sound(DS21,Fs,8)

pause(4)

disp('The original Signal-2.');
sound(Signal2,Fs,8);
pause(4);
disp('The Demodulated Signal-2.');
sound(DS22,Fs,8)

pause(4)

disp('The original Signal-3.');
sound(Signal3,Fs,8);
pause(4);
disp('The Demodulated Signal-3.');
sound(DS23,Fs,8)





