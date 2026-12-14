using Source_Services.EF;

namespace Source_Services.Services.Common
{
    public interface ICommonServices
    {
        Task<IEnumerable<ChiNhanh>> GetChiNhanhsAsync();
        Task<IEnumerable<ThongBaoDTO>> GetDanhSachThongBaoAsync(int chiNhanhId, int userId);
        Task<bool> MarkReadAsync(int userId, List<int> listThongBaoIds);

    }
}
