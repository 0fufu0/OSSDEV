package com.Mybatis.mapper;

import com.Mybatis.pojo.Relation;
import org.apache.ibatis.annotations.Param;

import java.util.List;

/**
 * 用户与品牌关系Mapper
 */
public interface RelationMapper {

    /**
     * 根据用户ID查询关系
     */
    Relation selectByUserId(int userId);

    /**
     * 根据品牌ID查询所有用户ID
     */
    List<Integer> selectUserIdsByBrandId(int brandId);

    /**
     * 插入关系
     */
    int insert(Relation relation);

    /**
     * 更新用户的品牌关系
     */
    int updateByUserId(@Param("userId") int userId, @Param("brandId") int brandId);

    /**
     * 删除用户关系
     */
    int deleteByUserId(int userId);

    /**
     * 删除品牌下所有关系
     */
    int deleteByBrandId(int brandId);
}
