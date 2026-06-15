#include <stdio.h>
int main() {
	int interger1;
	int interger2;
	int interger3;
	int sum;
	printf("Enter the first integer: ");
	scanf("%d",&interger1);
	printf("Enter the second integer: ");
	scanf("%d",&interger2);
	printf("Enter the third integer: ");
	scanf("%d",&interger3);
	sum = interger1 + interger2+interger3;
	printf("The sum of %d, %d, and %d is %d",interger1,interger2,interger3,sum);
	return 0;
}