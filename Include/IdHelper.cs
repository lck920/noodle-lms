using System;
using System.Data.SqlClient;

namespace NoodleLearningSystem.Include
{
    /// <summary>
    /// Generates unique, human-readable display codes for Users and Tickets.
    /// Format: [PREFIX][5 random digits][MMYYYY]
    ///   Member  → STD + 5 digits + MMYYYY   e.g. STD839470322026
    ///   Lecturer→ LT  + 5 digits + MMYYYY   e.g. LT4729203 2026
    ///   Admin   → ADM + 5 digits + MMYYYY   e.g. ADM134580312026
    ///   Ticket  → RPT + 5 digits + MMYYYY   e.g. RPT720480312026
    /// </summary>
    public static class IdHelper
    {
        private static readonly Random _rng = new Random();

        public static string GenerateUserCode(string role)
        {
            string prefix;
            switch (role)
            {
                case "Member":   prefix = "STD"; break;
                case "Lecturer": prefix = "LT";  break;
                default:         prefix = "ADM"; break;
            }
            return Generate(prefix, "Users", "UserCode");
        }

        public static string GenerateTicketCode()
        {
            return Generate("RPT", "SupportTickets", "TicketCode");
        }

        // ---------------------------------------------------------
        private static string Generate(string prefix, string table, string column)
        {
            string suffix = DateTime.Now.ToString("MMyyyy"); // e.g. 032026
            string code;
            int attempts = 0;

            do
            {
                int rand = _rng.Next(10000, 99999); // 5-digit random
                code = prefix + rand + suffix;      // e.g. STD839470032026
                attempts++;
                if (attempts > 200) break; // safety — extremely unlikely to hit
            }
            while (CodeExists(table, column, code));

            return code;
        }

        private static bool CodeExists(string table, string column, string code)
        {
            string sql = $"SELECT COUNT(*) FROM {table} WHERE {column} = @Code";
            object result = DB.ExecuteScalar(sql, new SqlParameter[] { new SqlParameter("@Code", code) });
            return result != null && (int)result > 0;
        }
    }
}
