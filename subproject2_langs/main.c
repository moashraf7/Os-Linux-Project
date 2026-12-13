#include <stdio.h>

int main() {

    printf("==== Simple Calculator ====\n");
    double num1, num2;
    printf("Enter first number: ");
    scanf("%lf", &num1);

    printf("Enter second number: ");
    scanf("%lf", &num2);

    printf("\n1. Addition\n");
    printf("2. Subtraction\n");
    printf("3. Multiplication\n");
    printf("4. Division\n");
    int choice;
    printf("Choose operation: ");
    scanf("%d", &choice);

    if(choice == 1 ){
	printf( "Result = %.1f\n", num1 + num2);
    }
    else if(choice == 2 ) {
	printf( "Result = %.1f\n", num1 - num2);
    }
    else if(choice == 3 ) {
        printf( "Result = %.1f\n " , num1 * num2);
    }
    else if(choice == 4 ) {
	if (num2 != 0 ) {
		printf( "Result = %.1f\n ",  num1 / num2);
        } else {
		printf("Error: Cannot divide by zero.\n");
              }
	}
    else {
         printf("Invalid choice.\n");
         }
     return 0;
}


