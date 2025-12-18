package com.Mybatis.service.impl;

import com.Mybatis.exception.BusinessException;
import com.Mybatis.mapper.RelationMapper;
import com.Mybatis.mapper.UserMapper;
import com.Mybatis.pojo.Relation;
import com.Mybatis.pojo.User;
import com.Mybatis.service.UserService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;

/**
 * 用户Service实现类
 */
@Service
@Transactional
public class UserServiceImpl implements UserService {

    private static final Logger logger = LoggerFactory.getLogger(UserServiceImpl.class);

    @Autowired
    private UserMapper userMapper;

    @Autowired
    private RelationMapper relationMapper;

    @Override
    public List<User> selectAll() {
        logger.info("查询所有用户");
        return userMapper.selectAll();
    }

    @Override
    public List<User> selectAllByPermission(User currentUser) {
        if (currentUser == null || currentUser.getPermission() == null) {
            throw new BusinessException("未登录或权限不明");
        }
        
        int permission = currentUser.getPermission();
        
        // 0:超管，查询所有用户
        if (permission == 0) {
            logger.info("超管查询所有用户");
            return userMapper.selectAll();
        }
        
        // 1:品牌管理员，查询所属品牌的所有用户
        if (permission == 1) {
            Relation relation = relationMapper.selectByUserId(currentUser.getId());
            if (relation == null) {
                logger.warn("品牌管理员未关联品牌，返回空列表");
                return new java.util.ArrayList<>();
            }
            List<Integer> userIds = relationMapper.selectUserIdsByBrandId(relation.getBrandId());
            if (userIds == null || userIds.isEmpty()) {
                return new java.util.ArrayList<>();
            }
            // 根据用户ID列表查询用户
            List<User> allUsers = userMapper.selectAll();
            List<User> result = new java.util.ArrayList<>();
            for (User u : allUsers) {
                if (userIds.contains(u.getId())) {
                    result.add(u);
                }
            }
            logger.info("品牌管理员查询品牌 {} 下的 {} 个用户", relation.getBrandId(), result.size());
            return result;
        }
        
        // 2:普通用户，只查询自己所属品牌的所有用户
        Relation relation = relationMapper.selectByUserId(currentUser.getId());
        if (relation == null) {
            logger.warn("普通用户未关联品牌，返回空列表");
            return new java.util.ArrayList<>();
        }
        List<Integer> userIds = relationMapper.selectUserIdsByBrandId(relation.getBrandId());
        if (userIds == null || userIds.isEmpty()) {
            return new java.util.ArrayList<>();
        }
        List<User> allUsers = userMapper.selectAll();
        List<User> result = new java.util.ArrayList<>();
        for (User u : allUsers) {
            if (userIds.contains(u.getId())) {
                result.add(u);
            }
        }
        logger.info("普通用户查询品牌 {} 下的 {} 个用户", relation.getBrandId(), result.size());
        return result;
    }

    @Override
    public User selectById(Integer id) {
        if (id == null || id <= 0) {
            throw new BusinessException("用户ID不能为空或小于等于0");
        }
        logger.info("根据ID查询用户, id: {}", id);
        User user = userMapper.selectById(id);
        if (user == null) {
            throw new BusinessException("用户不存在");
        }
        return user;
    }

    @Override
    public User login(String username, String password) {
        if (username == null || username.trim().isEmpty()) {
            throw new BusinessException("用户名不能为空");
        }
        if (password == null || password.trim().isEmpty()) {
            throw new BusinessException("密码不能为空");
        }

        logger.info("用户登录, username: {}", username);
        User user = userMapper.select(username, password);
        if (user == null) {
            throw new BusinessException("用户名或密码错误");
        }
        return user;
    }

    @Override
    public boolean addUser(User user, Integer brandId) {
        if (user == null) {
            throw new BusinessException("用户信息不能为空");
        }
        if (user.getUsername() == null || user.getUsername().trim().isEmpty()) {
            throw new BusinessException("用户名不能为空");
        }
        if (user.getPassword() == null || user.getPassword().trim().isEmpty()) {
            throw new BusinessException("密码不能为空");
        }
        
        // 如果要创建超管，检查是否已经有超管
        if (user.getPermission() != null && user.getPermission() == 0) {
            List<User> allUsers = userMapper.selectAll();
            for (User u : allUsers) {
                if (u.getPermission() != null && u.getPermission() == 0) {
                    throw new BusinessException("已存在超级管理员，无法再添加");
                }
            }
        }
        
        // 如果 permission 为 null，默认设为普通用户
        if (user.getPermission() == null) {
            user.setPermission(2);
        }

        logger.info("添加用户, username: {}, permission: {}", user.getUsername(), user.getPermission());
        int rows = userMapper.insert(user);
        
        // 如果提供了 brandId，建立关系
        if (rows > 0 && brandId != null) {
            Relation relation = new Relation();
            relation.setUserId(user.getId());
            relation.setBrandId(brandId);
            relationMapper.insert(relation);
            logger.info("建立用户 {} 与品牌 {} 的关系", user.getId(), brandId);
        }
        
        return rows > 0;
    }

    @Override
    public boolean updateUser(User user) {
        if (user == null || user.getId() == null) {
            throw new BusinessException("用户ID不能为空");
        }

        logger.info("更新用户信息, id: {}", user.getId());
        int rows = userMapper.update(user);
        return rows > 0;
    }

    @Override
    public boolean deleteById(Integer id) {
        if (id == null || id <= 0) {
            throw new BusinessException("用户ID不能为空或小于等于0");
        }

        logger.info("删除用户, id: {}", id);
        // 先删关系（如果开启了 ON DELETE CASCADE 则不需要，这里保险起见）
        relationMapper.deleteByUserId(id);
        
        int rows = userMapper.deleteById(id);
        return rows > 0;
    }

    @Override
    public boolean hasPermissionToOperate(User currentUser, Integer targetUserId) {
        if (currentUser == null || currentUser.getPermission() == null) {
            return false;
        }
        if (targetUserId == null) {
            return false;
        }
        
        int permission = currentUser.getPermission();
        
        // 0:超管，可以操作任何用户
        if (permission == 0) {
            return true;
        }
        
        // 2:普通用户，只能操作自己
        if (permission == 2) {
            return currentUser.getId().equals(targetUserId);
        }
        
        // 1:品牌管理员，可以操作同品牌的用户
        Relation currentRelation = relationMapper.selectByUserId(currentUser.getId());
        Relation targetRelation = relationMapper.selectByUserId(targetUserId);
        
        if (currentRelation == null || targetRelation == null) {
            return false;
        }
        
        return currentRelation.getBrandId().equals(targetRelation.getBrandId());
    }
}
