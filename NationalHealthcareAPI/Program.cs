
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.EntityFrameworkCore;
using Microsoft.IdentityModel.Tokens;
using NationalHealthcareAPI.Data;

var builder = WebApplication.CreateBuilder(args);

// REGISTER SERVICES
builder.Services.AddControllers();

builder.Services.AddMemoryCache();

// SQL SERVER DATABASE CONNECTION
builder.Services.AddDbContext<NHCPKContext>(options =>
    options.UseSqlServer(
        builder.Configuration.GetConnectionString("NHCPKConnection")
    )
);

// JWT AUTHENTICATION
var jwtKey = builder.Configuration["Jwt:Key"];

if (string.IsNullOrWhiteSpace(jwtKey))
{
    throw new InvalidOperationException(
        "JWT signing key is not configured."
    );
}

var signingKey = new SymmetricSecurityKey(
    Convert.FromBase64String(jwtKey)
);

builder.Services.AddAuthentication(
    JwtBearerDefaults.AuthenticationScheme
)
.AddJwtBearer(options =>
{
    options.TokenValidationParameters =
        new TokenValidationParameters
        {
            ValidateIssuer = true,
            ValidIssuer = builder.Configuration["Jwt:Issuer"],

            ValidateAudience = true,
            ValidAudience = builder.Configuration["Jwt:Audience"],

            ValidateLifetime = true,

            ValidateIssuerSigningKey = true,
            IssuerSigningKey = signingKey,

            ClockSkew = TimeSpan.FromSeconds(30)
        };
});

// AUTHORIZATION
builder.Services.AddAuthorization();

// OPEN API
builder.Services.AddOpenApi();

var app = builder.Build();

// HTTP REQUEST PIPELINE
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseAuthentication();

app.UseAuthorization();

app.MapControllers();

app.Run();
