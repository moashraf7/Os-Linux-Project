import java.util.Scanner;

public class Main {
    public static void main(String[] args) {

        System.out.println("==== Simple Calculator ====");

        Scanner input = new Scanner(System.in);

        System.out.print("Enter first number: ");
        double num1 = input.nextDouble();
	System.out.print("Enter second number: ");
        double num2 = input.nextDouble();
	System.out.println("\n1. Addition");
	System.out.println("2. Subtraction");
	System.out.println("3. Multiplication");
	System.out.println("4. Division");
	System.out.print("Choose operation: ");
	int choice = input.nextInt();
	if (choice == 1) {
		System.out.println("Result: " + (num1 + num2));
        }
	else if (choice == 2) {
		System.out.println("Result: " + (num1 - num2));
	}
	else if (choice == 3) {
		System.out.println("Result: " + (num1 * num2));
	}
	else if (choice == 4) {
		if (num2 != 0 ) {
			System.out.println("Result: " + (num1 / num2));
		} else {
			System.out.println("Error: Cannot divide by zero.");
		}
	}
	else {
		System.out.println("Invalid choice.");
	}
	input.close();
    }
}
