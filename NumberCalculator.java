public class NumberCalculator {

    private int number1;
    private int number2;

    public NumberCalculator(int a, int b) {
        number1 = a;
        number2 = b; // Regel 2: Leerzeichen um "=" ergänzt
    }

    public static void main(String[] args) { // Regel 3: "{" steht jetzt in derselben Zeile wie der Methodenkopf
        int a = 5; // Regel 2: Leerzeichen um "=" ergänzt
        int b = 10; // Regel 1: Variable "B" zu "b" (small camelCase)
        int sumOfNumbers = a + b; // Regel 1: "sumofNumbers" zu "sumOfNumbers", Regel 2: Leerzeichen um "=", "B" zu "b"
        System.out.println("Summe: " + sumOfNumbers); // Regel 1: Variablenname angepasst

        NumberCalculator calculator = new NumberCalculator(15, 20);
        calculator.calculateSum();
    }

    public void calculateSum() { // Regel 3: "{" steht jetzt in derselben Zeile wie der Methodenkopf
        int result = number1 + number2; // Regel 2: Leerzeichen um "=" ergänzt
        System.out.println("Result: " + result); // Regel 2: Leerzeichen um "+" ergänzt
    }
}
