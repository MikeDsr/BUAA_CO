# BUAA_CO

> 2026年北航计算机组成课程项目（高工）

## 课程情况

北航计算机组成分为理论课和实验课，其中实验部分是8个project，从第四周开始每周上机考试，先以pre引入，随后每周推进，最终实现一个基于verilog硬件语言开发的、五级全速转发的MIPS流水线CPU，以及一个C语言实现的cache模拟器。下面给出高工各p情况：

- **p0**：logisim
- **p1**：verilog
- **p2**：MIPS汇编语言
- **p3**：课下是用logisim实现一个单周期CPU，支持add，sub，ori，lw，sw，beq，lui，nop，课上新增三条指令
- **p4**：用verilog实现一个单周期CPU，多加了jal和jr，课上同样新增三条指令
- **p5X**：单周期异常中断处理。课上第一题是课下的强测，然后是两个新指令
- **p6**：流水线CPU，支持add，sub，ori，lw，sw，beq，lui，nop，jal，jr共10条指令，课上新增三条指令
- **p7**：cache实验，C语言实现。课上第一题的课下的强测，然后是一道综合题，基于课下csim.c修改

## 个人博客讲解

https://blog.mikedsr.top/posts/buaa_co/

## 仓库布局

p3~p7X是我的相应project的课下代码及设计文档、测试，均已通过课程组测评机的强测。

⚠️注意：课程组会对往届及同届代码进行严格查重，坚守纪律底线，不要抄袭代码！！！