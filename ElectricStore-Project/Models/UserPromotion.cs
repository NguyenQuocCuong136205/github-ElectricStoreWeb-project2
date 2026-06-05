using System;
using System.Collections.Generic;

namespace ElectricStore_Project.Models;

public partial class UserPromotion
{
    public int Id { get; set; }

    public int UserId { get; set; }

    public int PromotionId { get; set; }

    public bool? IsUsed { get; set; }

    public DateTime? CreatedAt { get; set; }

    public virtual User User { get; set; } = null!;

    public virtual Promotion Promotion { get; set; } = null!;
}
