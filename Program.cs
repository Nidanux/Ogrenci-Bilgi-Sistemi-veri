var builder = WebApplication.CreateBuilder(args);

// ✅ MVC
builder.Services.AddControllersWithViews();

// ✅ SESSION EKLENDİ (EN KRİTİK SATIR)
builder.Services.AddSession();

var app = builder.Build();

// ✅ ERROR HANDLING
if (!app.Environment.IsDevelopment())
{
    app.UseExceptionHandler("/Home/Error");
    app.UseHsts();
}

app.UseHttpsRedirection();
app.UseStaticFiles();

app.UseRouting();

// ✅ SESSION AKTİF EDİLDİ (ÇOK KRİTİK)
app.UseSession();

app.UseAuthorization();

// ✅ DEFAULT ROUTE → Login başlasın
app.MapControllerRoute(
    name: "default",
    pattern: "{controller=Account}/{action=Login}/{id?}");

app.Run();
