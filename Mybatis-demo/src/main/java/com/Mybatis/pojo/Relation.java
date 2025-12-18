package com.Mybatis.pojo;

/**
 * 用户与品牌关系实体
 * 表明用户属于哪个品牌
 */
public class Relation {
    private Integer id;
    private Integer userId;
    private Integer brandId;

    public Integer getId() {
        return id;
    }

    public void setId(Integer id) {
        this.id = id;
    }

    public Integer getUserId() {
        return userId;
    }

    public void setUserId(Integer userId) {
        this.userId = userId;
    }

    public Integer getBrandId() {
        return brandId;
    }

    public void setBrandId(Integer brandId) {
        this.brandId = brandId;
    }

    @Override
    public String toString() {
        return "Relation{" +
                "id=" + id +
                ", userId=" + userId +
                ", brandId=" + brandId +
                '}';
    }
}
