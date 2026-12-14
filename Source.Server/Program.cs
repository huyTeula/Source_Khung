using Dapper;
using Microsoft.AspNetCore.Authentication.JwtBearer;
using Microsoft.AspNetCore.StaticFiles;
using Microsoft.IdentityModel.Tokens;
using Source_DAL.DapperContext;
using Source_Services.Helpers;
using Source_Services.Services.Account;
using Source_Services.Services.Common;
using Source_Services.Services.Users;
using System.Text;
using static Source_DAL.DapperContext.DapperContext;

var builder = WebApplication.CreateBuilder(args);
var jwtSettings = builder.Configuration.GetSection("JwtSettings");
var key = Encoding.ASCII.GetBytes(jwtSettings["Key"] ?? "ptc_cap_ma_nhan_vien_by_tran_gia_huy");
// Add services to the container.
SqlMapper.AddTypeHandler(new SqlTimeOnlyTypeHandler()); // Đăng ký SqlTimeOnlyTypeHandler để xử lý kiểu dữ liệu TimeOnly
var connectionString = builder.Configuration.GetConnectionString("DefaultConnection")
    ?? throw new InvalidOperationException("Connection string 'DefaultConnection' is not configured.");
builder.Services.AddScoped<IDapperContext>(provider => new DapperContext(connectionString));
builder.Services.AddScoped<IAccountServices, AcccountServices>();
builder.Services.AddScoped<IUserServices, UserServices>();
builder.Services.AddScoped<ICommonServices, CommonServices>();
// Learn more about configuring OpenAPI at https://aka.ms/aspnet/openapi
//builder.Services.AddControllers();
builder.Services.AddControllers(options =>
{
    options.Filters.Add<HeaderFilter>(); // Đăng ký ở đây
});
builder.Services.AddOpenApi();
builder.Services.AddSignalR();
builder.Services.AddCors();

builder.Services.AddAuthentication(options =>
{
    options.DefaultAuthenticateScheme = JwtBearerDefaults.AuthenticationScheme;
    options.DefaultChallengeScheme = JwtBearerDefaults.AuthenticationScheme;
})
.AddJwtBearer(options =>
{
    options.RequireHttpsMetadata = false;
    options.SaveToken = true;
    options.TokenValidationParameters = new TokenValidationParameters
    {
        ValidateIssuerSigningKey = true,
        IssuerSigningKey = new SymmetricSecurityKey(key),
        ValidateIssuer = false, // Set true nếu bạn muốn check Issuer
        ValidateAudience = false, // Set true nếu bạn muốn check Audience
        ClockSkew = TimeSpan.Zero // Loại bỏ thời gian trễ mặc định (5 phút) khi check hết hạn
    };
});
builder.Services.AddAuthorization();
var app = builder.Build();
app.UseDefaultFiles();
app.MapStaticAssets();
app.UseCors(options => options
    .WithOrigins("http://localhost:4200", // URL của Angular
    "http://localhost:5005" // URL Flutter
    )
    .AllowAnyMethod()
    .AllowAnyHeader()
    .AllowCredentials()); // BẮT BUỘC ĐỂ DÙNG COOKIE
// Configure the HTTP request pipeline.
if (app.Environment.IsDevelopment())
{
    app.MapOpenApi();
}

app.UseHttpsRedirection();
var provider = new FileExtensionContentTypeProvider();
provider.Mappings[".docx"] = "application/vnd.openxmlformats-officedocument.wordprocessingml.document";
provider.Mappings[".doc"] = "application/msword";
provider.Mappings[".pdf"] = "application/pdf";
app.UseStaticFiles();
app.UseRouting();
app.UseAuthentication();
app.UseAuthorization();
app.MapHub<ThongBao>("/hubs/thongbao");
app.MapControllers();

app.MapFallbackToFile("/index.html");

app.Run();
