using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Source_Services.Helpers;

namespace Source.Server.Controllers
{
    [Authorize]
    public abstract class BaseController : ControllerBase
    {
        protected int CurrentChiNhanhId => HttpContext.Items[HeaderFilter.ItemKey]
            is int id ? id : throw new InvalidOperationException("Không xác định được Chi nhánh.");
    }
}
