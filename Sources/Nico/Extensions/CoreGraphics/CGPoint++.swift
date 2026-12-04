import CoreGraphics

// MARK: - 命名空间入口
extension CGPoint: NCExtension {}

// MARK: - 向量属性
public extension CGPoint {
    /// 向量长度(到原点的距离)
    /// - Returns: 计算结果
    var nc_length: CGFloat {
        sqrt(self.x * self.x + self.y * self.y)
    }

    /// 向量长度的平方
    /// - Returns: 计算结果
    var nc_lengthSquared: CGFloat {
        self.x * self.x + self.y * self.y
    }

    /// 单位向量(归一化)若长度为 0,返回 `.zero`
    /// - Returns: 坐标点
    var nc_normalized: CGPoint {
        let len = self.nc_length
        guard len > 0 else { return .zero }
        return self.nc_divided(by: len)
    }

    /// 与另一个向量的点积(dot product)
    /// - Parameter other: 坐标点
    /// - Returns: 计算结果
    func nc_dot(_ other: CGPoint) -> CGFloat {
        self.x * other.x + self.y * other.y
    }
}

// MARK: - 计算
public extension CGPoint {
    /// 计算到另一点的欧几里得距离
    /// - Parameter point: 目标点
    /// - Returns: 非负距离值
    func nc_distance(to point: CGPoint) -> CGFloat {
        let dx = point.x - self.x
        let dy = point.y - self.y
        return sqrt(dx * dx + dy * dy)
    }

    /// 计算到另一点的距离平方(避免开方,用于高效比较)
    /// - Parameter point: 目标点
    /// - Returns: 距离的平方
    func nc_distanceSquared(to point: CGPoint) -> CGFloat {
        let dx = point.x - self.x
        let dy = point.y - self.y
        return dx * dx + dy * dy
    }

    /// 返回当前点与另一点的中点
    /// - Parameter other: 坐标点
    /// - Returns: 坐标点
    func nc_midpoint(to other: CGPoint) -> CGPoint {
        CGPoint(x: (self.x + other.x) / 2, y: (self.y + other.y) / 2)
    }
}

// MARK: - 运算方法
public extension CGPoint {
    /// 与另一个点逐分量相加
    /// - Parameter other: 坐标点
    /// - Returns: 坐标点
    func nc_adding(_ other: CGPoint) -> CGPoint {
        CGPoint(x: self.x + other.x, y: self.y + other.y)
    }

    /// 将另一个点逐分量累加到自身
    /// - Parameter other: 坐标点
    mutating func nc_add(_ other: CGPoint) {
        self = self.nc_adding(other)
    }

    /// 与另一个点逐分量相减
    /// - Parameter other: 坐标点
    /// - Returns: 坐标点
    func nc_subtracting(_ other: CGPoint) -> CGPoint {
        CGPoint(x: self.x - other.x, y: self.y - other.y)
    }

    /// 将另一个点逐分量从自身减去
    /// - Parameter other: 坐标点
    mutating func nc_subtract(_ other: CGPoint) {
        self = self.nc_subtracting(other)
    }

    /// 对两个分量同时乘以标量
    /// - Parameter scalar: 标量系数
    /// - Returns: 坐标点
    func nc_scaled(by scalar: CGFloat) -> CGPoint {
        CGPoint(x: self.x * scalar, y: self.y * scalar)
    }

    /// 对两个分量同时乘以标量(就地修改)
    /// - Parameter scalar: 标量系数
    mutating func nc_scale(by scalar: CGFloat) {
        self = self.nc_scaled(by: scalar)
    }

    /// 对两个分量同时除以标量,标量为 0 时返回 `.zero`
    /// - Parameter scalar: 标量系数
    /// - Returns: 坐标点
    func nc_divided(by scalar: CGFloat) -> CGPoint {
        guard scalar != 0 else { return .zero }
        return CGPoint(x: self.x / scalar, y: self.y / scalar)
    }

    /// 对两个分量同时除以标量(就地修改)
    /// - Parameter scalar: 标量系数
    mutating func nc_divide(by scalar: CGFloat) {
        self = self.nc_divided(by: scalar)
    }
}
