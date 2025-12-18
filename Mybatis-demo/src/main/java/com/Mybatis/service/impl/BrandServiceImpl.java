package com.Mybatis.service.impl;

import com.Mybatis.exception.BusinessException;
import com.Mybatis.mapper.BrandMapper;
import com.Mybatis.mapper.RelationMapper;
import com.Mybatis.pojo.Brand;
import com.Mybatis.pojo.Relation;
import com.Mybatis.pojo.User;
import com.Mybatis.service.BrandService;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;

/**
 * 品牌Service实现类
 */
@Service
@Transactional
public class BrandServiceImpl implements BrandService {

    private static final Logger logger = LoggerFactory.getLogger(BrandServiceImpl.class);

    @Autowired
    private BrandMapper brandMapper;

    @Autowired
    private RelationMapper relationMapper;

    @Override
    public List<Brand> selectAll() {
        logger.info("查询所有品牌");
        return brandMapper.selectAll();
    }

    @Override
    public List<Brand> selectAllByPermission(User currentUser) {
        if (currentUser == null || currentUser.getPermission() == null) {
            throw new BusinessException("未登录或权限不明");
        }
        
        int permission = currentUser.getPermission();
        
        // 0:超管，查询所有品牌
        if (permission == 0) {
            logger.info("超管查询所有品牌");
            return brandMapper.selectAll();
        }
        
        // 1:品牌管理员 和 2:普通用户，只查询自己所属品牌
        Relation relation = relationMapper.selectByUserId(currentUser.getId());
        if (relation == null) {
            logger.warn("用户未关联品牌，返回空列表");
            return new java.util.ArrayList<>();
        }
        
        Brand brand = brandMapper.selectById(relation.getBrandId());
        List<Brand> result = new java.util.ArrayList<>();
        if (brand != null) {
            result.add(brand);
        }
        logger.info("用户查询自己的品牌, brandId: {}", relation.getBrandId());
        return result;
    }

    @Override
    public Brand selectById(Integer id) {
        if (id == null || id <= 0) {
            throw new BusinessException("品牌ID不能为空或小于等于0");
        }
        logger.info("根据ID查询品牌, id: {}", id);
        Brand brand = brandMapper.selectById(id);
        if (brand == null) {
            throw new BusinessException("品牌不存在");
        }
        return brand;
    }

    @Override
    public List<Brand> selectByCondition(Map<String, Object> params) {
        logger.info("多条件动态查询品牌, params: {}", params);
        return brandMapper.selectByCondition(params);
    }

    @Override
    public List<Brand> selectByConditionSingle(Brand brand) {
        logger.info("单条件动态查询品牌, brand: {}", brand);
        return brandMapper.selectByConditionSingle(brand);
    }

    @Override
    public boolean addBrand(Brand brand) {
        if (brand == null) {
            throw new BusinessException("品牌信息不能为空");
        }
        if (brand.getBrandName() == null || brand.getBrandName().trim().isEmpty()) {
            throw new BusinessException("品牌名称不能为空");
        }
        if (brand.getCompanyName() == null || brand.getCompanyName().trim().isEmpty()) {
            throw new BusinessException("公司名称不能为空");
        }
        
        logger.info("添加品牌, brandName: {}", brand.getBrandName());
        brandMapper.add(brand);
        return true;
    }

    @Override
    public int updateBrand(Brand brand) {
        if (brand == null || brand.getId() == null) {
            throw new BusinessException("品牌ID不能为空");
        }
        
        logger.info("更新品牌信息, id: {}", brand.getId());
        int rows = brandMapper.update(brand);
        if (rows == 0) {
            throw new BusinessException("品牌不存在或更新失败");
        }
        return rows;
    }

    @Override
    public boolean deleteById(Integer id) {
        if (id == null || id <= 0) {
            throw new BusinessException("品牌ID不能为空或小于等于0");
        }
        
        logger.info("删除品牌, id: {}", id);
        brandMapper.deleteById(id);
        return true;
    }

    @Override
    public boolean deleteByIds(int[] ids) {
        if (ids == null || ids.length == 0) {
            throw new BusinessException("品牌ID数组不能为空");
        }
        
        logger.info("批量删除品牌, 数量: {}", ids.length);
        brandMapper.deleteByIds(ids);
        return true;
    }

    @Override
    public boolean hasPermissionToOperate(User currentUser, Integer brandId) {
        if (currentUser == null || currentUser.getPermission() == null) {
            return false;
        }
        if (brandId == null) {
            return false;
        }
        
        int permission = currentUser.getPermission();
        
        // 0:超管，可以操作任何品牌
        if (permission == 0) {
            return true;
        }
        
        // 1:品牌管理员 和 2:普通用户，只能操作自己所属品牌
        Relation relation = relationMapper.selectByUserId(currentUser.getId());
        if (relation == null) {
            return false;
        }
        
        return relation.getBrandId().equals(brandId);
    }
}
