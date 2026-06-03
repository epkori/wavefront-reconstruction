# README_DEV_QZ



Fix and update QZ's own branches.



## 2. 2024-07-08

### 2.a If the pupil radius is underestimated

The pupil radius is now always being underestimated.

In some papers it mentions the mathematical relationship between the original wavefront and a cropped one but with same center. 

According to that equation, the intuitive understanding that "the concentric crop of a wavefront has the same estimated focal distance", is wrong.

The focal distance has something to do with higher ZC rather than defocus term only.

### 2.b Joined check with SH generation code

In **precondition** that the spots matching is correct and the pupil radius is accurate,  the test script can give **proper Zernike Coefficients**.





## 1. 2024-06-14

### 1a. Completed

1. verify that with 1D/0D SH images from Yuta's SH image generation code, the test code can output proper results. (but not perfect results, i.e., error close to 0.01D). this is absolute mode.
1. refine pupil center&radius calculation in the func of displacement calculation, to make it more "robust": 

- now the pupil center is based on the mass center of the spots indexes wrt. lens grid
- now the pupil radius is based on the distances to the sub-center of lens grid, rather than the  spots center

### 1b. TO DO

1. on going check with reference mode:

- already update ref. map -->  **refData_6uw_v2.mat**

2. radius issue

3.  spot detection issue