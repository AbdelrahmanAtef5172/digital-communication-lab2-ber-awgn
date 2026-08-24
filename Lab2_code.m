clear all;close all;clc;           
N = 1000000;                % Number of bits generated for every SNR value
SNR_dB = 0:2:30;            % SNR values in dB (from 0 to 30 dB, step of 2 dB)
num_SNR = length(SNR_dB);   % Number of SNR points in the range
BER = zeros(1, num_SNR);    % Matrix to save the probability of error for every SNR value


for k = 1 : num_SNR                         % Loop over all SNR values
    bits = randi([0 1], 1, N);              % creates one row with N random bits (0 or 1) Generate a random binary data vector  
    Rx_sequence = my_awgn(bits, SNR_dB(k)); % Add noise to the transmitted bits using the my_awgn function
    detected_bits = (Rx_sequence >= 0.5);   %  If Rx_sequence >= 0.5  --> the bit is decided to be '1' otherwise it is decided to be '0'
    errors = xor(bits, detected_bits);      %  xor(bits, detected_bits) returns 1 where the original bit and the detected bit are different 
    num_errors = sum(errors);               %  Count the number of errors (number of bits that were flipped by the noise)
    BER(k) = num_errors / N;                % Compute the probability of error (BER)
    fprintf('SNR = %2d dB  -->  BER = %.3e \n', SNR_dB(k), BER(k)); 
end


% Plot BER vs SNR
figure;                       
semilogy(SNR_dB, BER, '-o', 'LineWidth', 1.5);    % logarithmic plot of BER vs SNR on y axis because BER is very small (between 0 and 1)
xlabel('SNR (dB)');                              
ylabel('Bit Error Rate (BER)'); %
title('BER versus SNR (Monte-Carlo simulation)');   
grid on;                        

% Find the SNR at which the system is nearly without error
zero_idx = find(BER == 0, 1);   % Index of the first SNR with BER = 0
if ~isempty(zero_idx)           % Only error-free if there is at least one SNR value with BER = 0
    fprintf('The system is nearly without error at SNR = %d dB\n', ...
            SNR_dB(zero_idx));
end


% function to add AWGN noise to the signal
function Rx = my_awgn(signal, snr_dB)
    signal_power = mean(signal .^ 2);    % Measure the signal power (about 0.5) every sample squared and averaged over all samples
    snr_linear   = 10 ^ (snr_dB / 10);   % Convert SNR from dB to linear scale ratio 
    noise_std    = sqrt(signal_power / snr_linear);  % Noise strength needed    
    Rx = signal + noise_std * randn(size(signal)); % Add Gaussian noise (zero mean, unit variance) scaled to noise_std
end
