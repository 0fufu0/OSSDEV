package com.Mybatis.service;

import com.Mybatis.pojo.User;

import java.util.List;

/**
 * 用户Service接口
 */
public interface UserService {

    /**
     * 查询所有用户
     * @return 用户列表
     */
    List<User> selectAll();

    /**
     * 根据当前登录用户的权限，查询可见的用户列表
     * @param currentUser 当前登录用户
     * @return 用户列表
     */
    List<User> selectAllByPermission(User currentUser);

    /**
     * 根据ID查询用户
     * @param id 用户ID
     * @return 用户对象
     */
    User selectById(Integer id);

    /**
     * 根据用户名和密码查询用户（登录）
     * @param username 用户名
     * @param password 密码
     * @return 用户对象
     */
    User login(String username, String password);

    /**
     * 添加用户（同时建立品牌关系）
     * @param user 用户对象
     * @param brandId 品牌ID
     * @return 是否添加成功
     */
    boolean addUser(User user, Integer brandId);

    /**
     * 更新用户信息
     * @param user 用户对象
     * @return 是否更新成功
     */
    boolean updateUser(User user);

    /**
     * 根据ID删除用户（同时删除关系）
     * @param id 用户ID
     * @return 是否删除成功
     */
    boolean deleteById(Integer id);

    /**
     * 检查用户是否有权限操作目标用户
     * @param currentUser 当前登录用户
     * @param targetUserId 目标用户ID
     * @return 是否有权限
     */
    boolean hasPermissionToOperate(User currentUser, Integer targetUserId);
}
