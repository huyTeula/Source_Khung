namespace Source_Services.EF
{
    public class User
    {
        public int UserId { get; set; }
        public string UserName { get; set; }
        public string Password { get; set; }
        public string TenNguoiDung { get; set; }
        public int ChiNhanhId { get; set; }
        public string TenChiNhanh { get; set; } //Trường ảo, không có cột db
        public bool IsDeleted { get; set; }
        public string TrangThai { get; set; }
        public string RefreshToken { get; set; }
        public DateTime? ExpiryToken { get; set; }
        public bool IsActived { get; set; }
    }
    public class UserRoles
    {
        public int UserId { get; set; }
        public int RoleId { get; set; }
    }
}

