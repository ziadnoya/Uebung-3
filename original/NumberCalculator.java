public class NumberCalculator {

    private int number1;
    private int number2;

    public NumberCalculator(int a, int b) {
        number1 = a;
        number2=b;
    }

    public static void main(String[] args)
    {
        int a=5;
        int B = 10;
        int sumofNumbers=a + B;
        System.out.println("Summe: " + sumofNumbers);

        NumberCalculator calculator = new NumberCalculator(15, 20);
        calculator.calculateSum();
    }

    public void calculateSum()
    {
        int result=number1 + number2;
        System.out.println("Result: "+result);
    }
}
