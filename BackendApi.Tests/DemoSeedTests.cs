using BackendApi.Data;
using BackendApi.Services;
using FluentAssertions;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Xunit;

namespace BackendApi.Tests;

public sealed class DemoSeedTests
{
    [Fact]
    public async Task Seeder_CreatesCompleteDemoEnvironmentWithUsablePasswords()
    {
        var options = new DbContextOptionsBuilder<AppDbContext>()
            .UseInMemoryDatabase($"seed-{Guid.NewGuid():N}")
            .Options;
        await using var db = new AppDbContext(options);
        var configuration = new ConfigurationBuilder()
            .AddInMemoryCollection(new Dictionary<string, string?>
            {
                ["SeedData:AdminPassword"] = "AdminDemo!2026",
                ["SeedData:TeacherPassword"] = "TeacherDemo!2026",
                ["SeedData:StudentPassword"] = "StudentDemo!2026"
            })
            .Build();
        var passwords = new PasswordService();

        await DbSeeder.SeedAsync(db, passwords, configuration);

        passwords.Verify("AdminDemo!2026", (await db.Users.SingleAsync(u => u.Email == "admin@school.com")).PasswordHash)
            .Should().BeTrue();
        passwords.Verify("TeacherDemo!2026", (await db.Users.SingleAsync(u => u.Email == "teacher@school.com")).PasswordHash)
            .Should().BeTrue();
        passwords.Verify("StudentDemo!2026", (await db.Users.SingleAsync(u => u.Email == "student@school.com")).PasswordHash)
            .Should().BeTrue();

        var demoClass = await db.Classes.SingleAsync();
        demoClass.Name.Should().Be("Class 10");
        demoClass.Section.Should().Be("A");

        var demoSubject = await db.Subjects.SingleAsync();
        demoSubject.Name.Should().Be("Mathematics");
        demoSubject.Code.Should().Be("MATH-101");

        var student = await db.Users.SingleAsync(user => user.Email == "student@school.com");
        student.ClassId.Should().Be(demoClass.Id);

        var allocation = await db.TeacherAllocations.SingleAsync();
        allocation.TeacherEmail.Should().Be("teacher@school.com");
        allocation.ClassId.Should().Be(demoClass.Id);
        allocation.SubjectId.Should().Be(demoSubject.Id);

        var assignment = await db.Assignments.SingleAsync();
        assignment.Title.Should().Be("Algebra Practice - Demo");
        assignment.IsDraft.Should().BeFalse();
        assignment.ClassId.Should().Be(demoClass.Id);
        assignment.SubjectId.Should().Be(demoSubject.Id);
        assignment.DueDate.Should().NotBeNull();
        assignment.DueDate!.Value.Should().BeAfter(DateTime.UtcNow);

        // Seeding must be safe to call again and must not duplicate demo data.
        await DbSeeder.SeedAsync(db, passwords, configuration);
        (await db.Users.CountAsync()).Should().Be(3);
        (await db.Classes.CountAsync()).Should().Be(1);
        (await db.Subjects.CountAsync()).Should().Be(1);
        (await db.TeacherAllocations.CountAsync()).Should().Be(1);
        (await db.Assignments.CountAsync()).Should().Be(1);
    }
}
