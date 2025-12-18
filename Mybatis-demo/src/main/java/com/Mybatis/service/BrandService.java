package com.Mybatis.service;

import com.Mybatis.pojo.Brand;
import com.Mybatis.pojo.User;

import java.util.List;
import java.util.Map;

/**
 * 品牌Service接口
 */
public interface BrandService {

    /**
     * 查询所有品牌
     * @return 品牌列表
     */
    List<Brand> selectAll();

    /**
     * 根据当前登录用户的权限，查询可见的品牌列表
     * @param currentUser 当前登录用户
     * @return 品牌列表
     */
    List<Brand> selectAllByPermission(User currentUser);

    /**
     * 根据ID查询品牌
     * @param id 品牌ID
     * @return 品牌对象
     */
    Brand selectById(Integer id);

    /**
     * 多条件动态查询品牌
     * @param params 查询参数Map
     * @return 品牌列表
     */
    List<Brand> selectByCondition(Map<String, Object> params);

    /**
     * 单条件动态查询品牌
     * @param brand 品牌对象
     * @return 品牌列表
     */
    List<Brand> selectByConditionSingle(Brand brand);

    /**
     * 添加品牌
     * @param brand 品牌对象
     * @return 是否添加成功
     */
    boolean addBrand(Brand brand);

    /**
     * 更新品牌信息
     * @param brand 品牌对象
     * @return 更新影响的行数
     */
    int updateBrand(Brand brand);

    /**
     * 根据ID删除品牌
     * @param id 品牌ID
     * @return 是否删除成功
     */
    boolean deleteById(Integer id);

    /**
     * 批量删除品牌
     * @param ids 品牌ID数组
     * @return 是否删除成功
     */
    boolean deleteByIds(int[] ids);

    /**
     * 检查用户是否有权限操作目标品牌
     * @param currentUser 当前登录用户
     * @param brandId 目标品牌ID
     * @return 是否有权限
     */
    boolean hasPermissionToOperate(User currentUser, Integer brandId);
}
