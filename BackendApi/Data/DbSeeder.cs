using BackendApi.Models;
using BackendApi.Services;
using Microsoft.EntityFrameworkCore;

namespace BackendApi.Data;

public static class DbSeeder
{
    public static async Task SeedAsync(AppDbContext db, PasswordService passwordService, IConfiguration configuration)
    {
        // Demo data is intentionally created only for a completely fresh user database.
        // Never overwrite accounts or academic data in an existing installation.
        if (await db.Users.AnyAsync()) return;

        var adminPassword = GetRequiredSeedPassword(configuration, "AdminPassword");
        var teacherPassword = GetRequiredSeedPassword(configuration, "TeacherPassword");
        var studentPassword = GetRequiredSeedPassword(configuration, "StudentPassword");

        var demoClass = new ClassEntity
        {
            Name = "Class 10",
            Section = "A"
        };
        var demoSubject = new Subject
        {
            Name = "Mathematics",
            Code = "MATH-101"
        };

        db.Classes.Add(demoClass);
        db.Subjects.Add(demoSubject);
        await db.SaveChangesAsync();

        var admin = new User
        {
            Email = "admin@school.com",
            PasswordHash = passwordService.Hash(adminPassword),
            Role = "Admin"
        };
        var teacher = new User
        {
            Email = "teacher@school.com",
            PasswordHash = passwordService.Hash(teacherPassword),
            Role = "Teacher"
        };
        var student = new User
        {
            Email = "student@school.com",
            PasswordHash = passwordService.Hash(studentPassword),
            Role = "Student",
            ClassId = demoClass.Id
        };

        db.Users.AddRange(admin, teacher, student);
        await db.SaveChangesAsync();

        db.TeacherAllocations.Add(new TeacherAllocation
        {
            TeacherEmail = teacher.Email,
            ClassId = demoClass.Id,
            SubjectId = demoSubject.Id
        });

        db.Assignments.Add(new Assignment
        {
            Title = "Algebra Practice - Demo",
            Description = "Solve 2x + 5 = 17 and factorize x² - 9. Show your working for both questions.",
            MaxMarks = 20,
            CreatedDate = DateTime.UtcNow,
            DueDate = DateTime.UtcNow.AddDays(7),
            IsDraft = false,
            ClassId = demoClass.Id,
            SubjectId = demoSubject.Id
        });

        await db.SaveChangesAsync();
    }

    private static string GetRequiredSeedPassword(IConfiguration configuration, string key)
    {
        var password = configuration[$"SeedData:{key}"];
        if (string.IsNullOrWhiteSpace(password) || password.Length < 12)
        {
            throw new InvalidOperationException($"SeedData:{key} is required and must be at least 12 characters when demo seeding is enabled.");
        }

        return password;
    }
}
