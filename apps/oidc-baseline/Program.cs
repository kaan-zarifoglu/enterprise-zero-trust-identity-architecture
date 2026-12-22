using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authentication.OpenIdConnect;
using Microsoft.Identity.Web;

var builder = WebApplication.CreateBuilder(args);
builder.Logging.SetMinimumLevel(LogLevel.Warning);
builder.Logging.AddFilter("Microsoft.Hosting.Lifetime", LogLevel.Information);
builder.WebHost.ConfigureKestrel(options => options.ListenLocalhost(5001, endpoint => endpoint.UseHttps()));
builder.Services.Configure<Microsoft.AspNetCore.HostFiltering.HostFilteringOptions>(
    options => options.AllowedHosts.Add("localhost"));

var tenantId = RequiredId("AzureAd:TenantId");
var clientId = RequiredId("AzureAd:ClientId");
var clientSecret = builder.Configuration["AzureAd:ClientSecret"];
if (string.IsNullOrWhiteSpace(clientSecret))
    throw new InvalidOperationException("Set AzureAd__ClientSecret privately before starting the lab.");

builder.Services.AddAuthentication(OpenIdConnectDefaults.AuthenticationScheme)
    .AddMicrosoftIdentityWebApp(options =>
    {
        options.Instance = "https://login.microsoftonline.com/";
        options.TenantId = tenantId;
        options.ClientId = clientId;
        options.ClientSecret = clientSecret;
        options.CallbackPath = "/signin-oidc";
        options.ResponseType = "code";
        options.UsePkce = true;
        options.SaveTokens = false;
        options.Scope.Clear();
        options.Scope.Add("openid");
        options.Scope.Add("profile");
    },
    cookies =>
    {
        cookies.Cookie.Name = "__Host-ZtPilotBaseline";
        cookies.Cookie.SecurePolicy = CookieSecurePolicy.Always;
        cookies.ExpireTimeSpan = TimeSpan.FromMinutes(15);
        cookies.SlidingExpiration = false;
    });
builder.Services.AddAuthorization();

var app = builder.Build();
app.Use(async (context, next) =>
{
    context.Response.Headers.CacheControl = "no-store";
    await next();
});
app.UseAuthentication();
app.UseAuthorization();

app.MapGet("/", () => Results.Content(
    """
    <!doctype html>
    <html lang="en"><meta charset="utf-8"><title>Pilot OIDC baseline</title>
    <h1>Pilot OIDC baseline</h1>
    <p>Use the assigned pilot account in a private browser window.</p>
    <a href="/baseline">Sign in with Microsoft Entra ID</a>
    </html>
    """, "text/html; charset=utf-8"));

app.MapGet("/baseline", () => Results.Content(
    """
    <!doctype html>
    <html lang="en"><meta charset="utf-8"><title>Pilot OIDC baseline</title>
    <h1>OIDC sign-in succeeded</h1>
    <p>app-zt-mfa-pilot-lab</p>
    <p>Close this private browser window after recording the result.</p>
    </html>
    """, "text/html; charset=utf-8")).RequireAuthorization();

app.Run();

string RequiredId(string key)
{
    if (!Guid.TryParse(builder.Configuration[key], out var id) || id == Guid.Empty)
        throw new InvalidOperationException($"Set {key} to the lab application's actual GUID.");
    return id.ToString();
}
