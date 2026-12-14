using Microsoft.AspNetCore.Mvc;
using Source_Services.Services.Common;

namespace Source.Server.Controllers
{
    [Route("api/[controller]")]
    [ApiController]
    public class CommonController(ICommonServices commonServices) : BaseController
    {
        private readonly ICommonServices _commonServices = commonServices;

        [HttpGet("[action]")]
        public async Task<IActionResult> GetChiNhanh()
        {
            var result = await _commonServices.GetChiNhanhsAsync();
            return Ok(result);
        }
        [HttpGet("[action]")]
        public async Task<IActionResult> GetMyNotifications(int userId)
        {
            try
            {
                var result = await _commonServices.GetDanhSachThongBaoAsync(CurrentChiNhanhId, userId);
                return Ok(result);
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Lỗi hệ thống: {ex.Message}");
            }
        }
        [HttpPost("[action]")]
        public async Task<IActionResult> MarkAsReadBulk([FromBody] List<int> thongBaoIds, int userId)
        {
            try
            {
                await _commonServices.MarkReadAsync(userId, thongBaoIds);
                return Ok(new { message = "Đã cập nhật trạng thái đọc thành công." });
            }
            catch (Exception ex)
            {
                return StatusCode(500, $"Lỗi hệ thống khi cập nhật trạng thái đọc: {ex.Message}");
            }
        }
    }
}
