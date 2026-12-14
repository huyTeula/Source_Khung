using Source_DAL.DapperContext;
using Source_Services.EF;

namespace Source_Services.Services.Common
{
    // Chứa các service nhỏ
    public class CommonServices : ICommonServices
    {
        private readonly IDapperContext _dapperContext;
        public CommonServices(IDapperContext dapperContext)
        {
            _dapperContext = dapperContext;
        }
        public async Task<IEnumerable<ChiNhanh>> GetChiNhanhsAsync()
        {
            string sql = @"SELECT * FROM ChiNhanh";
            return await _dapperContext.GetSQLAsync<ChiNhanh>(sql);
        }
        public async Task<IEnumerable<ThongBaoDTO>> GetDanhSachThongBaoAsync(int chiNhanhId, int userId)
        {
            string sql = @"
                SELECT tb.Id, tb.NoiDung, tb.CreatedAt, tb.ChiNhanhId,
                    CASE 
                        WHEN dtb.UserId IS NOT NULL THEN 1 
                        ELSE 0 
                    END AS IsRead
                FROM ThongBao tb
                LEFT JOIN DocThongBao dtb ON tb.Id = dtb.ThongBaoId AND dtb.UserId = @UserId
                WHERE tb.ChiNhanhId = @ChiNhanhId
                ORDER BY tb.CreatedAt DESC"; // Thông báo mới nhất luôn xếp lên đầu tiên

            return await _dapperContext.GetSQLAsync<ThongBaoDTO>(sql, new { ChiNhanhId = chiNhanhId, UserId = userId });
        }
        public async Task<bool> MarkReadAsync(int userId, List<int> listThongBaoIds)
        {
            if (listThongBaoIds == null || !listThongBaoIds.Any()) return true;

            string sql = @"
                INSERT INTO DocThongBao (ThongBaoId, UserId)
                SELECT tbId, @UserId
                FROM (
                    SELECT Id AS tbId 
                    FROM ThongBao 
                    WHERE Id IN @ListThongBaoIds
                ) AS Temp
                WHERE NOT EXISTS (
                    SELECT 1 FROM DocThongBao
                    WHERE ThongBaoId = Temp.tbId AND UserId = @UserId)";

            int rowsAffected = await _dapperContext.ExecuteSQLAsync(sql, new
            {
                UserId = userId,
                ListThongBaoIds = listThongBaoIds // Truyền nguyên cái List/Array vào đây
            });

            return rowsAffected > 0;
        }

    }
}
