function [code_length, payload, total_capacity, total_code, total_code_length, total_payload]= Calculate_Payload(distribution, code, capacity)
n=length(code);
code_length=zeros(1,n);
for i =1:n
    if strcmp(code{i},'-')
        code_length(i)=0;
    else
        code_length(i)=length(code{i});
    end

end

%payload calculating
 payload=capacity-code_length;

 total_capacity=sum(distribution .*capacity);
 total_code_length=sum(distribution .*code_length);
 total_payload = sum(distribution .* payload);
end
