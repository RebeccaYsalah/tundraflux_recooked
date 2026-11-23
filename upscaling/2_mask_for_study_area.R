# creates masks for the study area
# contact: matti.kummu@aalto.fi

library(terra)
library(tidyverse)


### ----------------------------------------------------------------------------
# CHANGES: Setting working directory and find data
library(here)
source(here("config.R"))
### ----------------------------------------------------------------------------



### ----------------------------------------------------------------------------
# CHANGES: Use our dirs instead to find fies

# set working directory the path that this script is located in
# setwd(dirname(rstudioapi::getActiveDocumentContext()$path))

# soil
# https://apgc.awi.de/collection/ncscdv2 (Northern Circumpolar Soil Carbon Database, Circum-Arctic Region, geotiff-files -> 1.0 deg, geotiff, circumpolar NCSCDv2)
# https://apgc.awi.de/dataset/ncscdv2-circumarctic-geotiff/resource/92c980f8-ac16-4795-bc36-f91273d65b10

# NCSCDv2_Circumpolar_WGS84_SOCC30_1deg.tif  -> SOCC30_circumpolar_crs3995.tif (name in the script)

#SOC_crs3995 <- rast("data_in/SOCC30_circumpolar_crs3995.tif")
SOC_crs4326 <- rast(file.path(data_dir, "SOCC30_circumpolar_crs3995.tif")) # we don't have that file. Would have to download it from SoilGrids and do some preprocessing that is not given.


# set soil to 3995
# crs3995 <- crs(SOC_crs3995) # did not work, maybe because of different file
crs3995 <- "EPSG:3995"
SOC_crs3995 <- project(SOC_crs4326, crs3995, method = "bilinear")
# ------------------------------------------------------------------------------

# permafrost area
# https://apgc.awi.de/dataset/pex/resource/18fe2e48-fe60-4b0b-9469-7cb361542f61

pf_prob_crs3995 <-  project(rast(file.path(data_dir, "UiO_PEX_PERPROB_5.0_20181128_2000_2016_NH/UiO_PEX_PERPROB_5.0_20181128_2000_2016_NH.tif")), 
                            crs3995)
# extend soil extent

SOC_crs3995_ext <- extend(SOC_crs3995,pf_prob_crs3995)
writeRaster(x = SOC_crs3995_ext, filename = file.path(output_data_dir,"SOC_crs3995_ext.tif"), gdal="COMPRESS=LZW",overwrite=T) # CHANGED to match our structure


pf_prob_crs3995_soil <-  project(rast(file.path(data_dir,"UiO_PEX_PERPROB_5.0_20181128_2000_2016_NH/UiO_PEX_PERPROB_5.0_20181128_2000_2016_NH.tif")), SOC_crs3995_ext)

# Plot to see if it makes sense
plot(pf_prob_crs3995_soil, main = "Permafrost probability (resampled to soil grid)")


pf_prob_crs3995_soil[pf_prob_crs3995_soil>0] = 1
writeRaster(x = pf_prob_crs3995_soil, filename = file.path(output_data_dir, "pf_prob_crs3995_soil.tif"), gdal="COMPRESS=LZW",overwrite=T) # CHANGED to match our structure
pf_prob_crs3995 <- rast(file.path(output_data_dir, "pf_prob_crs3995.tif"))

# land mask

land_mask <- !is.na(rast(file.path(data_dir,"UiO_PEX_PERPROB_5.0_20181128_2000_2016_NH/UiO_PEX_PERPROB_5.0_20181128_2000_2016_NH.tif")))
land_mask_crs3995 <-  project(land_mask, SOC_crs3995_ext)

# new:
plot(land_mask_crs3995, main = "Land Mask")

writeRaster(x = land_mask_crs3995,
            filename = file.path(output_data_dir,"land_mask_crs3995.tif"), gdal="COMPRESS=LZW",overwrite=T)

# tundra mask
#-------------------------------------------------------------------------------
# CHANGES: link leads nowhere
# http://137.229.50.172/geodata/arcticAtlasMaster.gdb  

# new link: https://data.arcticatlas.org/geodata/cp/ -> cp_veg_la_shp
#-------------------------------------------------------------------------------

maskTundra <- vect(file.path(data_dir,"cp_veg_la_shp/cp_veg_la.shp")) %>% 
  project(land_mask_crs3995) %>% 
  terra::rasterize(land_mask_crs3995,"PHYSIOG", na.rm =T) 

# alpine mask
# source: https://onlinelibrary.wiley.com/doi/full/10.1111/ecog.05012
# https://figshare.com/articles/dataset/Global_distribution_and_bioclimatic_characterization_of_alpine_biomes/11710002

zonesAlpine <- vect(file.path(data_dir,"alpine_clusters/alpine_clusters.shp"))
r_zonesAlpine <- rasterize(zonesAlpine,SOC_crs4326,field='cluster')
# New: plot
plot(r_zonesAlpine, main = "Alpine zones")

r_zonesAlpine[r_zonesAlpine > 0] <- 10
# New: Plot
plot(r_zonesAlpine, main = "Alpine zones")

r_zonesAlpine_crs3995 <- project(x=r_zonesAlpine,SOC_crs3995_ext)
# New: Plot
plot(r_zonesAlpine_crs3995, main = "Alpine zones")

writeRaster(x = r_zonesAlpine_crs3995, filename = file.path(output_data_dir,"alpine_zones.tif"), gdal="COMPRESS=LZW",overwrite=T)

#-------------------------------------------------------------------------------
# CHANGES: This was missing
maskAlpine <- project(r_zonesAlpine_crs3995, land_mask_crs3995, method = "near")
compareGeom(maskAlpine, maskTundra)   # should be TRUE
#-------------------------------------------------------------------------------

maskTundraAlpine <- maskAlpine
maskTundraAlpine[maskTundra > 0] = 1
maskTundraAlpine[maskTundraAlpine > 0] = 1

plot(maskTundraAlpine)

writeRaster(x = maskTundraAlpine,
            filename = file.path(output_data_dir, "maskTundraAlpine_crs3995.tif"), gdal="COMPRESS=LZW",overwrite=T)

# project to wgs84
#-------------------------------------------------------------------------------
# CHANGES: only using project gave empty raster
# maskTundraAlpine_crsWGS84 <- project(maskTundraAlpine, "EPSG:4326")
# use a template with the wanted extent instead
tmpl <- crop(SOC_crs4326, ext(-180, 180, 34, 90), snap = "in")
ext(tmpl)   

maskTundraAlpine_crsWGS84 <- project(maskTundraAlpine, tmpl, method = "near")


# New: Plot
plot(maskTundraAlpine_crsWGS84)

writeRaster(x = maskTundraAlpine_crsWGS84,
            filename = file.path(output_data_dir,"maskTundraAlpine_crs4326.tif"), gdal="COMPRESS=LZW",overwrite=T)


