using System;
using System.Data;
using Microsoft.Data.SqlClient;

internal class Program
{
    private static void Main()
    {
        var connectionString =
            "Server=Phila-Ntuli\\SQLEXPRESS;Database=SecurePaymentsDemo;Trusted_Connection=True;TrustServerCertificate=True;";

        Console.WriteLine("=== Secure Payments Console Demo ===");
        Console.WriteLine();

        int fromAccountId = ReadInt("FromAccountId (e.g., 1): ");
        decimal amount = ReadDecimal("Amount (e.g., 25.00): ");
        string currency = ReadCurrency("Currency (default ZAR): ", "ZAR");
        string reference = ReadString("Reference (e.g., DEMO-001): ", "DEMO-001");

        try
        {
            using (var conn = new SqlConnection(connectionString))
            using (var cmd = new SqlCommand("dbo.ProcessPayment", conn))
            {
                cmd.CommandType = CommandType.StoredProcedure;

                cmd.Parameters.Add("@FromAccountId", SqlDbType.Int).Value = fromAccountId;

                var pAmount = cmd.Parameters.Add("@Amount", SqlDbType.Decimal);
                pAmount.Precision = 18;
                pAmount.Scale = 2;
                pAmount.Value = amount;

                cmd.Parameters.Add("@Currency", SqlDbType.Char, 3).Value = currency;
                cmd.Parameters.Add("@Reference", SqlDbType.NVarChar, 64).Value = reference;

                conn.Open();

                using (var reader = cmd.ExecuteReader())
                {
                    if (reader.Read())
                    {
                        bool success = (bool)reader["Success"];
                        string paymentId = reader["PaymentId"] == DBNull.Value ? "N/A" : reader["PaymentId"].ToString();
                        string message = reader["Message"] == DBNull.Value ? "" : reader["Message"].ToString();

                        Console.WriteLine();
                        Console.WriteLine(success ? "SUCCESS" : "FAILED");
                        Console.WriteLine("Message  : " + message);
                        Console.WriteLine("PaymentId: " + paymentId);
                    }
                    else
                    {
                        Console.WriteLine("No result returned from stored procedure.");
                    }
                }
            }
        }
        catch (SqlException ex)
        {
            Console.WriteLine();
            Console.WriteLine("SQL ERROR");
            Console.WriteLine(ex.Message);
        }
        catch (Exception ex)
        {
            Console.WriteLine();
            Console.WriteLine("APP ERROR");
            Console.WriteLine(ex.Message);
        }

        Console.WriteLine();
        Console.WriteLine("Press any key to exit...");
        Console.ReadKey();
    }

    private static int ReadInt(string prompt)
    {
        while (true)
        {
            Console.Write(prompt);
            var input = Console.ReadLine();
            if (int.TryParse(input, out int value) && value > 0) return value;
            Console.WriteLine("Invalid number. Try again.");
        }
    }

    private static decimal ReadDecimal(string prompt)
    {
        while (true)
        {
            Console.Write(prompt);
            var input = Console.ReadLine();
            if (decimal.TryParse(input, out decimal value) && value > 0) return decimal.Round(value, 2);
            Console.WriteLine("Invalid amount. Try again.");
        }
    }

    private static string ReadCurrency(string prompt, string defaultValue)
    {
        Console.Write(prompt);
        var input = (Console.ReadLine() ?? "").Trim().ToUpper();
        if (string.IsNullOrWhiteSpace(input)) return defaultValue;
        if (input.Length == 3) return input;
        Console.WriteLine("Invalid currency. Using default.");
        return defaultValue;
    }

    private static string ReadString(string prompt, string defaultValue)
    {
        Console.Write(prompt);
        var input = (Console.ReadLine() ?? "").Trim();
        return string.IsNullOrWhiteSpace(input) ? defaultValue : input;
    }
}
