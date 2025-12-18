package com.Mybatis.mapper;

import com.Mybatis.pojo.Brand;
import org.apache.ibatis.annotations.Param;

import java.util.List;
import java.util.Map;

//通过该接口找到与其同名的配置文件，并在里面执行对应的sql语句
public interface BrandMapper {
    //该方法对应的是BrandMapper.xml中的select id，从而得以获取对应的sql语句
    List<Brand> selectAll();

    /*
        以下为查询功能实现
     */
    //查看详情（通过ID查询）
    Brand selectById(int id);

    /**条件查询（多条件动态查询）
     *  *参数接收
     *      散装参数：如果方法中有多个参数，需要使用@Param("SQL参数占位符名称")【一定要一致】
     *      对象参数: 对象的属性名称要和参数占位符名称一致
     *      map集合参数： sql中的参数名和map集合的键的名称对应上即可设置成功
     *
     * @param status
     * @param companyName
     * @param brandName
     * @return
     */
    //List<Brand> selectByCondition(@Param("status")int status, @Param("companyName")String companyName, @Param("brandName")String brandName);

    //List<Brand> selectByCondition(Brand brand);

    List<Brand> selectByCondition(Map map);

    //单条件动态查询
    List<Brand> selectByConditionSingle(Brand brand);


    /*
        以下为添加功能实现
     */
    void add(Brand brand);

    /*
        以下实现修改功能
     */
    int update(Brand brand);

    /*
        以下实现删除功能
     */
    void deleteById(int id);

    //批量删除,用@Param注解，改变map集合的默认名称
    void deleteByIds(@Param("ids") int[] ids);
}
