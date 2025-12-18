package com.Mybatis.mapper;

import com.Mybatis.pojo.User;
import org.apache.ibatis.annotations.Param;

import java.util.List;

//通过该接口找到与其同名的配置文件，并在里面执行对应的sql语句
public interface UserMapper {
    //该方法对应的是UserMapper.xml中的select id，从而得以获取对应的sql语句
    List<User> selectAll();

    User selectById(int id);

    /*MyBatis参数传递
        单个参数：
            POJO
            Map
            Collection
            List
            Array

        涉及多个参数时，MyBatis会将其封装为Map集合，并写上对应的键和值
        map.put("arg0",参数值1)
        map.put("param1",参数值1)
        map.put("arg1",参数值2)
        map.put("param2",参数值2)
    */
    User select(@Param("username") String username, @Param("password") String password);
    //User select(String username,Stringpassword);

    int insert(User user);

    int update(User user);

    int deleteById(int id);
}
