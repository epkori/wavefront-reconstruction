# 记录代码修补过程



## **Update**

TODO

- How to co-work in gitlab? maybe I need to use branch and need to write a common main function...
- 



## 2024-04-30







## **2024-04-28**

- Add another wavefront reconstruction method: directly utilizing derivatives.
- Create relative sub-region centers with reference images, and now displacement in each sub-region is based on the relative value.





## Time loop

> 2024-04-30

根据4月29日开会内容

1. offset 参考的lens array的中心；

   > Hi Frank, 
   > The offset I empirically found in x and y-directions is [40,80] pixels = [220, 440] um. 
   > There could be (slightly) better offset which is based on minimizing RMS between the spot positions around the center, but I don't believe it would drastically make everything better. 

2. 判断传统找配对的方法是否有问题

3. 检查wavefront reconstruction 的问题。**Interesting： 用仿真来验证？**

OPTIONAL:

4. 解析每个照片对应的dpt
5. 检查 tunable lens 的结果







> 2024-04-28

1. 用derivative 而不是 zernike基本项：  希望到37项（目前10项）
2. 找一下极限（最大最小）位置的focal distance



> 2024-04-24

1. 修补zernike 拟合的nan值的问题：
   - 修复半径内外的值的问题； **DONE**
   - 半径内部插值处理 **DONE**
2. 检查reference image，看看能不能得到什么启发。

3. ~~A trick: 如果wavefront 后去掉 xy倾斜，会得到接近的defocus吗？==似乎没啥影响==~~



> 2024-04-22

参考Erdem 文献：

1. ~~去掉底噪： ==thresholding + Gaussian filte==r~~

2. ~~去掉杂散光:   ==regionprops~==~~

3. 确定网格:  

   目前随机设置了一个。但是这是个需要好好考虑的问题。





> 2024-04-21

1. ~~修改figure plot，~~
2. ~~改成可以循环实现，调用reference的图~~
3. ~~修改对radii的最大的限制~~
4. ~~增加判断“这个图上没有波前” ?  ==暂时用半径的大小来判断==~~
5. ~~plot 最终结果~~//==最终结果里，还是有很多问题，发现实际的spot受到了杂散光的影响。== 
6. ~~波前的结果已中心为(0,0)~~



> 2024-04-20

目前存在的问题和需要修复的问题

1. 确定pupil中心的时候，如果是残缺的pupil，并不能很好的找到圆心。如何优化？

   ==最初使用所有亮度的质心，但是残缺的pupil就会引起偏离。现在采用的是 max(or mean) value of range x and range y==

   

2. 与（1）类似的小问题，如果一个pupil上亮度不均匀，通过质心来定圆心的方法就存在误差，圆心会偏向“更亮”的spots的方向。

   - ~~`这个问题应该是能修复的，**质心 --> 点数中心**  即可。`NO!~~

   - > 4-24  但是仍然有问题，因为一般情况下，亮的部分，点也很多，点数中心也会偏离，所以不行。

     ==见1.==

3. Zernike拟合时，扔掉pupil之外的点，不参与拟合且不参与绘画。

   目前采取的策略是，只运算 “dwdxy” 有值的点，其他该是nan的，还是nan。



4. 如何进行一系列的运算

   - 置信度？哪些图片是可以计算的，哪些是算不出结果，扔掉的

   - > 4-21 简单的置信度
     >
     > - 有效的点 占 圆 的多少？
     >
     > - 

5. 理论问题：是否可以直接将 ref 减去 test？ 

   这还是会牵扯到每张图（1） 圆心运算；（2）网格的稳定性
   
   chatgpt 说是可以 $$w_{test} - w_{ref}$$ 
   
   
   
   
   
   