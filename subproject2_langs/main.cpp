#include <iostream>
using namespace std;

int main() {

    cout << "==== Simple Calculator ====" << endl;
    double num1, num2;

    cout << "Enter first number: ";
    cin >> num1;
    cout << "Enter second number: ";
    cin >> num2;

    cout << "\n1. Addition\n" ;
    cout << "2. Subtraction\n" ;
    cout << "3. Multiplication\n" ;
    cout << "4. Division\n" ;

    int choice ;
    cout << "Choose operation: " ;
    cin >> choice ;

    if (choice == 1) {
         cout << "Result: " << (num1 + num2) << endl;
    }
    else if (choice == 2) {
         cout << "Result: " << (num1 - num2) << endl;
    }
    else if (choice == 3) {
         cout << "Result: " << (num1 * num2) << endl;
    }
    else if (choice == 4) {
	if ( num2 != 0 ){
                cout << "Result: " << (num1 / num2) << endl;
	} else{
	       cout<< " Error: Cannot divide by zero . " << endl ;
              }
    }else{
	cout << " Invalid choice . " << endl ;
        }
    return 0;
}
